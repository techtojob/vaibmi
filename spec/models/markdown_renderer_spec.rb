require "rails_helper"

RSpec.describe MarkdownRenderer do
  it "devuelve cadena vacía si el texto es nil o está en blanco" do
    expect(described_class.render(nil)).to eq("")
    expect(described_class.render("   ")).to eq("")
  end

  it "renderiza encabezados, párrafos y énfasis en HTML" do
    html = described_class.render("# Título\n\nTexto con **negrita**.")

    expect(html).to include("<h1>Título</h1>")
    expect(html).to include("<strong>negrita</strong>")
  end

  it "resalta bloques de código con sintaxis" do
    markdown = <<~MD
      ```ruby
      def hola
        "vaibmi"
      end
      ```
    MD

    html = described_class.render(markdown)

    expect(html).to include("<pre")
    expect(html).to include("<code")
    expect(html).to include("hola")
  end

  it "resalta con clases, sin estilos inline" do
    html = Capybara.string(described_class.render("```ruby\ndef hola\nend\n```"))

    expect(html).to have_css("pre .keyword", text: "def")
    expect(html).not_to have_css("[style]")
  end

  it "convierte las tablas" do
    html = Capybara.string(described_class.render("| Canal | Visitas |\n|---|---|\n| LinkedIn | 12 |"))

    expect(html).to have_css("table th", text: "Canal")
    expect(html).to have_css("table td", text: "LinkedIn")
  end

  it "no permite ejecutar HTML crudo peligroso" do
    html = described_class.render("<script>alert('xss')</script>\n\nHola")

    expect(html).not_to include("<script>")
    expect(html).to include("Hola")
  end
end
