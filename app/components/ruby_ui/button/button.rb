module RubyUI
  class Button < Base
    VARIANTS = {
      default: "bg-primary text-primary-foreground shadow-sm hover:bg-primary/90",
      destructive: "bg-destructive text-destructive-foreground shadow-sm hover:bg-destructive/90",
      outline: "border border-input bg-background shadow-sm hover:bg-accent hover:text-accent-foreground",
      secondary: "bg-secondary text-secondary-foreground shadow-sm hover:bg-secondary/80",
      ghost: "hover:bg-accent hover:text-accent-foreground",
      link: "text-primary underline-offset-4 hover:underline"
    }.freeze

    SIZES = {
      default: "h-9 px-4 py-2",
      sm: "h-8 rounded-md px-3 text-xs",
      lg: "h-10 rounded-md px-8",
      icon: "h-9 w-9"
    }.freeze

    def initialize(variant: :default, size: :default, **attrs)
      @variant = variant
      @size = size
      super(**attrs)
    end

    def view_template(&block)
      button(**merged_attrs, &block)
    end

    private

    def default_attrs
      {
        class: [
          "inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-lg text-sm font-medium",
          "transition-colors focus-visible:outline-none focus-visible:ring-1 focus-visible:ring-ring",
          "disabled:pointer-events-none disabled:opacity-50 cursor-pointer",
          VARIANTS[@variant],
          SIZES[@size]
        ].join(" ")
      }
    end
  end
end
