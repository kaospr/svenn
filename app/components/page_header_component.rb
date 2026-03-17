class PageHeaderComponent < ApplicationView
  def initialize(title:, subtitle: nil)
    @title = title
    @subtitle = subtitle
  end

  def view_template(&block)
    div(class: "flex items-center justify-between") do
      div do
        h1(class: "text-3xl font-bold tracking-tight font-serif text-foreground") { @title }
        if @subtitle
          p(class: "mt-1 text-muted-foreground") { @subtitle }
        end
      end

      yield if block_given?
    end
  end
end
