module RubyUI
  class Progress < Base
    def initialize(value: 0, **attrs)
      @value = value
      super(**attrs)
    end

    def view_template
      div(**merged_attrs) do
        div(
          class: "h-full bg-primary transition-all rounded-full",
          style: "width: #{@value.clamp(0, 100)}%"
        )
      end
    end

    private

    def default_attrs
      { class: "relative h-2 w-full overflow-hidden rounded-full bg-primary/20" }
    end
  end
end
