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

  it "no permite ejecutar HTML crudo peligroso" do
    html = described_class.render("<script>alert('xss')</script>\n\nHola")

    expect(html).not_to include("<script>")
    expect(html).to include("Hola")
  end
end
