module RubyUI
  class Card < Base
    def view_template(&block)
      div(**merged_attrs, &block)
    end

    private

    def default_attrs
      {
        class: "rounded-xl border border-border/60 bg-card text-card-foreground shadow-sm"
      }
    end
  end
end
