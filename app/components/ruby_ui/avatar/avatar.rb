module RubyUI
  class Avatar < Base
    def view_template(&block)
      div(**merged_attrs, &block)
    end

    private

    def default_attrs
      { class: "relative flex h-10 w-10 shrink-0 overflow-hidden rounded-full" }
    end
  end
end
