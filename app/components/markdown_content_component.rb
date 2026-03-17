class MarkdownContentComponent < Phlex::HTML
  ALLOWED_TAGS = %w[
    p br h1 h2 h3 h4 h5 h6
    ul ol li a strong em code pre blockquote
    table thead tbody tr th td hr del mark
  ].freeze

  ALLOWED_ATTRIBUTES = %w[href target rel class].freeze

  def initialize(content:)
    @content = content
  end

  def view_template
    div(class: "prose dark:prose-invert max-w-none") do
      raw safe_render_markdown
    end
  end

  private

  def safe_render_markdown
    return "" if @content.blank?

    html = markdown_renderer.render(normalize_code_fences(@content))
    ActionController::Base.helpers.sanitize(html, tags: ALLOWED_TAGS, attributes: ALLOWED_ATTRIBUTES)
  end

  def normalize_code_fences(text)
    text.gsub(/([^\n])\n(\s*```)/, "\\1\n\n\\2")
  end

  def markdown_renderer
    renderer = Redcarpet::Render::HTML.new(
      hard_wrap: true,
      link_attributes: { target: "_blank", rel: "noopener noreferrer" }
    )
    Redcarpet::Markdown.new(renderer,
      autolink: true,
      tables: true,
      fenced_code_blocks: true,
      strikethrough: true,
      highlight: true,
      no_intra_emphasis: true
    )
  end
end
