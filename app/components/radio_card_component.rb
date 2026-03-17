class RadioCardComponent < ApplicationView
  def initialize(name:, value:, checked: false, class_name: nil)
    @name = name
    @value = value.to_s
    @checked = checked
    @class_name = class_name
  end

  def view_template(&block)
    label(class: "relative cursor-pointer block") do
      input(
        type: "radio",
        name: @name,
        value: @value,
        checked: @checked,
        class: "peer sr-only"
      )
      div(class: radio_card_class) do
        yield if block_given?
      end
    end
  end

  private

  def radio_card_class
    base = "p-4 border-2 rounded-lg transition-all peer-checked:border-primary peer-checked:bg-primary/5 border-border hover:border-border/80"
    @class_name ? "#{base} #{@class_name}" : base
  end
end
