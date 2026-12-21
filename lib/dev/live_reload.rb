require "digest"
require "json"

module Dev
  # Middleware de desarrollo que refresca el navegador por polling.
  # Por qué polling y no inotify: en Docker Desktop sobre Windows los eventos
  # del sistema de ficheros no cruzan el bind mount (ver docs/operations.md).
  class LiveReload
    ENDPOINT = "/__dev/live_reload"
    SCRIPT_ENDPOINT = "/__dev/live_reload.js"
    SCRIPT_TAG = %(<script src="#{SCRIPT_ENDPOINT}" defer></script>)
    CLOSING_BODY = "</body>"
    CODE_GLOBS = [
      "app/**/*.{rb,erb,js}",
      "config/routes.rb",
      "config/locales/**/*"
    ].freeze

    def initialize(app, root: Rails.root, css_path: "app/assets/builds/tailwind.css", interval_ms: 1500)
      @app = app
      @root = Pathname.new(root)
      @css_path = @root.join(css_path)
      @interval_ms = interval_ms
    end

    def call(env)
      return status_response if get_request?(env, ENDPOINT)
      return script_response if get_request?(env, SCRIPT_ENDPOINT)

      status, headers, body = @app.call(env)
      return [ status, headers, body ] unless injectable?(status, headers)

      inject_script(status, headers, body)
    end

    private

    def get_request?(env, path)
      env["REQUEST_METHOD"] == "GET" && env["PATH_INFO"] == path
    end

    def status_response
      payload = JSON.generate(code: code_fingerprint, css: css_fingerprint)
      headers = {
        "content-type" => "application/json",
        "cache-control" => "no-store",
        "content-length" => payload.bytesize.to_s
      }
      [ 200, headers, [ payload ] ]
    end

    def script_response
      script = client_script
      headers = {
        "content-type" => "application/javascript; charset=utf-8",
        "cache-control" => "no-store",
        "content-length" => script.bytesize.to_s
      }
      [ 200, headers, [ script ] ]
    end

    def code_fingerprint
      digest = Digest::SHA256.new
      watched_files.each do |path|
        digest.update("#{path}:#{safe_mtime(path)}\n")
      end
      digest.hexdigest
    end

    def watched_files
      CODE_GLOBS.flat_map { |glob| Dir.glob(@root.join(glob)) }.uniq.sort
    end

    def css_fingerprint
      safe_mtime(@css_path)
    end

    def safe_mtime(path)
      File.mtime(path).to_f.to_s
    rescue Errno::ENOENT
      "0"
    end

    def injectable?(status, headers)
      status == 200 &&
        html_content_type?(headers) &&
        !encoded_response?(headers) &&
        !attachment_response?(headers)
    end

    def html_content_type?(headers)
      header_value(headers, "content-type").to_s.include?("text/html")
    end

    def encoded_response?(headers)
      header_value(headers, "content-encoding").present?
    end

    def attachment_response?(headers)
      header_value(headers, "content-disposition").to_s.downcase.include?("attachment")
    end

    def header_value(headers, name)
      headers.find { |key, _| key.casecmp?(name) }&.last
    end

    def inject_script(status, headers, body)
      html = read_body(body)
      insertion_index = html.rindex(CLOSING_BODY)
      return [ status, headers, [ html ] ] unless insertion_index

      injected = html.dup.insert(insertion_index, SCRIPT_TAG)
      updated_headers = update_content_length(headers, injected.bytesize)
      [ status, updated_headers, [ injected ] ]
    end

    def read_body(body)
      chunks = +"".b
      body.each { |chunk| chunks << chunk.to_s.b }
      chunks.force_encoding(Encoding::UTF_8)
      chunks.valid_encoding? ? chunks : chunks.force_encoding(Encoding::BINARY)
    ensure
      body.close if body.respond_to?(:close)
    end

    def update_content_length(headers, bytesize)
      updated = headers.reject { |key, _| key.casecmp?("content-length") }
      updated["content-length"] = bytesize.to_s
      updated
    end

    def client_script
      <<~JS
        (() => {
          if (window.__vaibmiLiveReload) return;
          window.__vaibmiLiveReload = true;

          let state = null;
          const refreshStylesheets = () => {
            const stamp = Date.now();
            document.querySelectorAll('link[rel="stylesheet"]').forEach((link) => {
              const url = new URL(link.href, window.location.origin);
              if (url.origin !== window.location.origin) return;
              url.searchParams.set("_lr", stamp);
              link.href = url.toString();
            });
          };

          const check = async () => {
            if (document.hidden) return;
            try {
              const res = await fetch("#{ENDPOINT}", { cache: "no-store" });
              if (!res.ok) return;
              const next = await res.json();
              if (!state) { state = next; return; }
              if (next.code !== state.code) {
                window.location.reload();
              } else if (next.css !== state.css) {
                state = next;
                refreshStylesheets();
              }
            } catch (_) {}
          };

          check();
          setInterval(check, #{@interval_ms});
        })();
      JS
    end
  end
end
