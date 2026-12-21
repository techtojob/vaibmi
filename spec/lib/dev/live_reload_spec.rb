require "rails_helper"
require "tmpdir"
require "json"
require Rails.root.join("lib/dev/live_reload")

RSpec.describe Dev::LiveReload do
  let(:tmp_root) { Pathname.new(Dir.mktmpdir) }

  after { FileUtils.remove_entry(tmp_root) }

  def build_middleware(app = ->(_env) { [ 200, { "content-type" => "text/html; charset=utf-8" }, [ "<html><body><h1>Hola</h1></body></html>" ] ] })
    described_class.new(app, root: tmp_root)
  end

  def write_project_file(relative_path, content = "x", mtime: nil)
    full_path = tmp_root.join(relative_path)
    FileUtils.mkdir_p(full_path.dirname)
    File.write(full_path, content)
    File.utime(mtime, mtime, full_path) if mtime
    full_path
  end

  describe "GET /__dev/live_reload" do
    it "devuelve 200 con JSON de huellas de code y css y sin caché" do
      write_project_file("app/views/home/show.html.erb", "<h1>Hola</h1>")
      write_project_file("app/assets/builds/tailwind.css", "body{}")

      status, headers, body = build_middleware.call("REQUEST_METHOD" => "GET", "PATH_INFO" => "/__dev/live_reload")
      payload = JSON.parse(body.join)

      expect(status).to eq(200)
      expect(headers["content-type"]).to eq("application/json")
      expect(headers["cache-control"]).to eq("no-store")
      expect(payload["code"]).to be_a(String).and(be_present)
      expect(payload["css"]).not_to eq("0")
    end

    it "cambia la huella de code cuando cambia el mtime de una vista sin cambiar css" do
      view_file = write_project_file("app/views/home/show.html.erb", "<h1>v1</h1>", mtime: Time.now - 10)
      write_project_file("app/assets/builds/tailwind.css", "body{}", mtime: Time.now - 10)
      middleware = build_middleware

      first = JSON.parse(middleware.call("REQUEST_METHOD" => "GET", "PATH_INFO" => "/__dev/live_reload").last.join)
      File.utime(Time.now, Time.now, view_file)
      second = JSON.parse(middleware.call("REQUEST_METHOD" => "GET", "PATH_INFO" => "/__dev/live_reload").last.join)

      expect(second["code"]).not_to eq(first["code"])
      expect(second["css"]).to eq(first["css"])
    end

    it "cambia la huella de css cuando cambia tailwind.css sin cambiar code" do
      write_project_file("app/views/home/show.html.erb", "<h1>v1</h1>", mtime: Time.now - 10)
      css_file = write_project_file("app/assets/builds/tailwind.css", "body{}", mtime: Time.now - 10)
      middleware = build_middleware

      first = JSON.parse(middleware.call("REQUEST_METHOD" => "GET", "PATH_INFO" => "/__dev/live_reload").last.join)
      File.utime(Time.now, Time.now, css_file)
      second = JSON.parse(middleware.call("REQUEST_METHOD" => "GET", "PATH_INFO" => "/__dev/live_reload").last.join)

      expect(second["css"]).not_to eq(first["css"])
      expect(second["code"]).to eq(first["code"])
    end
  end

  describe "GET /__dev/live_reload.js" do
    it "devuelve el script cliente como application/javascript sin caché" do
      status, headers, body = build_middleware.call("REQUEST_METHOD" => "GET", "PATH_INFO" => "/__dev/live_reload.js")
      script = body.join

      expect(status).to eq(200)
      expect(headers["content-type"]).to eq("application/javascript; charset=utf-8")
      expect(headers["cache-control"]).to eq("no-store")
      expect(headers["content-length"]).to eq(script.bytesize.to_s)
      expect(script).to include("/__dev/live_reload")
      expect(script).to include("window.location.reload()")
    end
  end

  describe "inyección del script cliente" do
    it "inyecta el script externo antes del último </body> en respuestas HTML 200 y actualiza Content-Length" do
      html = "<html><body><pre>&lt;/body&gt;</body></pre></body></html>"
      app = ->(_env) { [ 200, { "content-type" => "text/html; charset=utf-8", "content-length" => html.bytesize.to_s }, [ html ] ] }

      status, headers, body = build_middleware(app).call("REQUEST_METHOD" => "GET", "PATH_INFO" => "/")
      rendered = body.join

      expect(status).to eq(200)
      expect(rendered).to include('<script src="/__dev/live_reload.js" defer></script>')
      expect(rendered).to end_with('<script src="/__dev/live_reload.js" defer></script></body></html>')
      expect(headers["content-length"]).to eq(rendered.bytesize.to_s)
    end

    it "no modifica respuestas JSON" do
      json = '{"ok":true}'
      app = ->(_env) { [ 200, { "content-type" => "application/json" }, [ json ] ] }

      _status, _headers, body = build_middleware(app).call("REQUEST_METHOD" => "GET", "PATH_INFO" => "/api")

      expect(body.join).to eq(json)
    end

    it "no modifica fragmentos HTML sin </body>" do
      fragment = "<turbo-frame id='posts'><p>Hola</p></turbo-frame>"
      app = ->(_env) { [ 200, { "content-type" => "text/html" }, [ fragment ] ] }

      _status, _headers, body = build_middleware(app).call("REQUEST_METHOD" => "GET", "PATH_INFO" => "/posts")

      expect(body.join).to eq(fragment)
    end

    it "no modifica redirecciones ni respuestas de error" do
      app = ->(_env) { [ 302, { "content-type" => "text/html", "location" => "/login" }, [ "<html><body>Redirect</body></html>" ] ] }

      status, _headers, body = build_middleware(app).call("REQUEST_METHOD" => "GET", "PATH_INFO" => "/admin")

      expect(status).to eq(302)
      expect(body.join).not_to include("/__dev/live_reload.js")
    end

    it "no modifica respuestas con Content-Encoding" do
      html = "<html><body>Comprimido</body></html>"
      app = ->(_env) { [ 200, { "content-type" => "text/html", "content-encoding" => "gzip" }, [ html ] ] }

      _status, _headers, body = build_middleware(app).call("REQUEST_METHOD" => "GET", "PATH_INFO" => "/")

      expect(body.join).to eq(html)
    end

    it "no modifica descargas HTML con Content-Disposition attachment" do
      html = "<html><body>Descarga</body></html>"
      app = ->(_env) { [ 200, { "content-type" => "text/html", "content-disposition" => 'attachment; filename="export.html"' }, [ html ] ] }

      _status, _headers, body = build_middleware(app).call("REQUEST_METHOD" => "GET", "PATH_INFO" => "/export")

      expect(body.join).to eq(html)
    end

    it "maneja HTML con caracteres UTF-8 entregados en ASCII-8BIT sin error de encoding" do
      html = "<html><body><h1>Año nuevo en español</h1></body></html>".b
      app = ->(_env) { [ 200, { "content-type" => "text/html; charset=utf-8" }, [ html ] ] }

      status, _headers, body = build_middleware(app).call("REQUEST_METHOD" => "GET", "PATH_INFO" => "/")
      rendered = body.join

      expect(status).to eq(200)
      expect(rendered).to include("Año nuevo en español")
      expect(rendered).to include('<script src="/__dev/live_reload.js" defer></script>')
    end
  end
end
