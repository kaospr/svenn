class MarkdownContentComponent < Phlex::HTML
  ALLOWED_TAGS = %w[
    p br h1 h2 h3 h4 h5 h6
    ul ol li a strong em code pre blockquote
    table thead tbody tr th td hr del mark
  ].freeze

  ALLOWED_ATTRIBUTES = %w[href target rel class].freeze

  def initialize(content:, inline: false)
    @content = content
    @inline = inline
  end

  def view_template
    if @inline
      raw strip_wrapping_paragraph(safe_render_markdown)
    else
      div(class: "prose dark:prose-invert max-w-none") do
        raw safe_render_markdown
      end
    end
  end

  private

  def safe_render_markdown
    return "" if @content.blank?

    html = markdown_renderer.render(normalize_code_fences(@content))
    ActionController::Base.helpers.sanitize(html, tags: ALLOWED_TAGS, attributes: ALLOWED_ATTRIBUTES)
  end

  def strip_wrapping_paragraph(html)
    stripped = html.strip
    result = if stripped.start_with?("<p>") && stripped.end_with?("</p>") && stripped.scan("<p>").size == 1
      stripped.delete_prefix("<p>").delete_suffix("</p>").strip
    else
      stripped
    end
    result.html_safe # rubocop:disable Rails/OutputSafety -- already sanitized by safe_render_markdown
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
