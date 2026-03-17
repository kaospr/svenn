module RubyUI
  class Link < Base
    def view_template(&block)
      a(**merged_attrs, &block)
    end

    private

    def default_attrs
      { class: "text-primary underline-offset-4 hover:underline font-medium text-sm" }
    end
  end
end
