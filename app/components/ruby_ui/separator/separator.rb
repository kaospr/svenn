module RubyUI
  class Separator < Base
    def initialize(orientation: :horizontal, **attrs)
      @orientation = orientation
      super(**attrs)
    end

    def view_template
      div(role: "separator", **merged_attrs)
    end

    private

    def default_attrs
      orientation_class = @orientation == :horizontal ? "h-[1px] w-full" : "h-full w-[1px]"
      { class: "shrink-0 bg-border #{orientation_class}" }
    end
  end
end
