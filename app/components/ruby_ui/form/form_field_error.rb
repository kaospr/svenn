module RubyUI
  class FormFieldError < Base
    def view_template(&block)
      p(**merged_attrs, &block)
    end

    private

    def default_attrs
      { class: "text-[0.8rem] font-medium text-destructive" }
    end
  end
end
