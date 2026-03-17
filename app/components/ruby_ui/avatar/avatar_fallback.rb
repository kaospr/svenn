module RubyUI
  class AvatarFallback < Base
    def view_template(&block)
      div(**merged_attrs, &block)
    end

    private

    def default_attrs
      { class: "flex h-full w-full items-center justify-center rounded-full bg-primary/10 text-primary font-semibold" }
    end
  end
end
