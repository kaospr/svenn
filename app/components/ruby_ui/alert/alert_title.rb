module RubyUI
  class AlertTitle < Base
    def view_template(&block)
      h5(**merged_attrs, &block)
    end

    private

    def default_attrs
      { class: "mb-1 font-medium leading-none tracking-tight" }
    end
  end
end
