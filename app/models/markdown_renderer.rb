class MarkdownRenderer
  # Con el tema vacío, el resaltado sale con clases y sin estilos inline. Los
  # colores están en app/assets/tailwind/markdown.css.
  OPTIONS = {
    options: { extension: { table: true } },
    plugins: { syntax_highlighter: { theme: "" } }
  }.freeze

  def self.render(markdown)
    return "" if markdown.blank?

    Commonmarker.to_html(markdown.to_s, **OPTIONS).html_safe
  end
end
