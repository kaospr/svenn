module RubyUI
  class FormField < Base
    def view_template(&block)
      div(**merged_attrs, &block)
    end

    private

    def default_attrs
      { class: "space-y-2" }
    end
  end
end
