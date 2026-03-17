module RubyUI
  class AlertDescription < Base
    def view_template(&block)
      div(**merged_attrs, &block)
    end

    private

    def default_attrs
      { class: "text-sm [&_p]:leading-relaxed" }
    end
  end
end
