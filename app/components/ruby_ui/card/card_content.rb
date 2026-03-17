module RubyUI
  class CardContent < Base
    def view_template(&block)
      div(**merged_attrs, &block)
    end

    private

    def default_attrs
      { class: "p-6 pt-0" }
    end
  end
end
