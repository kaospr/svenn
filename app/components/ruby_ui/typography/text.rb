module RubyUI
  class Text < Base
    VARIANTS = {
      default: "text-foreground",
      muted: "text-muted-foreground",
      lead: "text-xl text-muted-foreground"
    }.freeze

    def initialize(variant: :default, as: :p, **attrs)
      @variant = variant
      @as = as
      super(**attrs)
    end

    def view_template(&block)
      send(@as, **merged_attrs, &block)
    end

    private

    def default_attrs
      { class: "text-sm #{VARIANTS[@variant]}" }
    end
  end
end
