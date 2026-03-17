module RubyUI
  class Alert < Base
    VARIANTS = {
      default: "bg-background text-foreground",
      destructive: "border-destructive/50 text-destructive [&>svg]:text-destructive",
      warning: "border-warning/50 bg-warning/10 text-warning-foreground [&>svg]:text-warning",
      success: "border-success/50 bg-success/10 text-foreground [&>svg]:text-success"
    }.freeze

    def initialize(variant: :default, **attrs)
      @variant = variant
      super(**attrs)
    end

    def view_template(&block)
      div(role: "alert", **merged_attrs, &block)
    end

    private

    def default_attrs
      {
        class: [
          "relative w-full rounded-lg border px-4 py-3 text-sm [&>svg+div]:translate-y-[-3px] [&>svg]:absolute [&>svg]:left-4 [&>svg]:top-4 [&>svg]:text-foreground [&>svg~*]:pl-7",
          VARIANTS[@variant]
        ].join(" ")
      }
    end
  end
end
