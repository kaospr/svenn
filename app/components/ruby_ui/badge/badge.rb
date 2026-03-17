module RubyUI
  class Badge < Base
    VARIANTS = {
      default: "border-transparent bg-primary text-primary-foreground shadow-sm",
      secondary: "border-transparent bg-secondary text-secondary-foreground",
      destructive: "border-transparent bg-destructive text-destructive-foreground shadow-sm",
      outline: "text-foreground",
      success: "border-transparent bg-success/15 text-success",
      warning: "border-transparent bg-warning/15 text-warning-foreground"
    }.freeze

    def initialize(variant: :default, **attrs)
      @variant = variant
      super(**attrs)
    end

    def view_template(&block)
      span(**merged_attrs, &block)
    end

    private

    def default_attrs
      {
        class: [
          "inline-flex items-center rounded-md border px-2.5 py-0.5 text-xs font-medium transition-colors",
          VARIANTS[@variant]
        ].join(" ")
      }
    end
  end
end
