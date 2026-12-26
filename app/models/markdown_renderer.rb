class MarkdownRenderer
  SYNTAX_THEME = "base16-ocean.dark"

  def self.render(markdown)
    return "" if markdown.blank?

    Commonmarker.to_html(
      markdown.to_s,
      plugins: { syntax_highlighter: { theme: SYNTAX_THEME } }
    ).html_safe
  end
end
