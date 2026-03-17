class EmptyStateComponent < ApplicationView
  def initialize(title:, description:, icon_path: nil)
    @title = title
    @description = description
    @icon_path = icon_path
  end

  def view_template(&block)
    div(class: "text-center py-12") do
      if @icon_path
        div(class: "mx-auto flex h-12 w-12 items-center justify-center rounded-full bg-muted mb-4") do
          svg(
            xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24",
            fill: "none", stroke: "currentColor", stroke_width: "2",
            stroke_linecap: "round", stroke_linejoin: "round",
            class: "h-6 w-6 text-muted-foreground"
          ) do |s|
            s.path(d: @icon_path)
          end
        end
      end

      h3(class: "text-sm font-medium text-foreground") { @title }
      p(class: "mt-1 text-sm text-muted-foreground") { @description }

      if block
        div(class: "mt-4") { yield }
      end
    end
  end
end
