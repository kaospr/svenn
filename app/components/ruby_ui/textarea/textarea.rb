module RubyUI
  class Textarea < Base
    TEXTAREA_CLASS = [
      "flex min-h-[60px] w-full rounded-lg border border-input bg-transparent px-3 py-2 text-sm shadow-sm",
      "placeholder:text-muted-foreground focus-visible:outline-none focus-visible:ring-1 focus-visible:ring-ring",
      "disabled:cursor-not-allowed disabled:opacity-50"
    ].join(" ").freeze

    def self.css_class
      TEXTAREA_CLASS
    end
  end
end
