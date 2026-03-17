class FormFieldComponent < ApplicationView
  def initialize(label: nil, error: nil)
    @label = label
    @error = error
  end

  def view_template(&block)
    render FormField do
      if @label
        render FormFieldLabel { @label }
      end
      yield if block_given?
      if @error
        render FormFieldError { @error }
      end
    end
  end
end
