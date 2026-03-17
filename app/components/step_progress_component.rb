class StepProgressComponent < ApplicationView
  STEPS = [
    { key: :learning_goals, label: "Goals" },
    { key: :prior_knowledge, label: "Knowledge" },
    { key: :pace_schedule, label: "Schedule" },
    { key: :learning_style, label: "Style" },
    { key: :review, label: "Review" }
  ].freeze

  def initialize(current_step:)
    @current_step = current_step
    @current_index = STEPS.index { |s| s[:key] == current_step } || 0
  end

  def view_template
    div(class: "mb-8") do
      div(class: "flex items-center justify-between") do
        STEPS.each_with_index do |step, index|
          div(class: "flex items-center") do
            render_step_circle(index)
            render_connector(index) if index < STEPS.length - 1
          end
        end
      end

      div(class: "flex justify-between mt-2") do
        STEPS.each do |step|
          span(class: "text-xs text-muted-foreground") { step[:label] }
        end
      end
    end
  end

  private

  def render_step_circle(index)
    classes = "flex items-center justify-center w-10 h-10 rounded-full text-sm font-semibold transition-colors"
    if index < @current_index
      div(class: "#{classes} bg-primary text-primary-foreground") do
        svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "w-5 h-5") do |s|
          s.polyline(points: "20 6 9 17 4 12")
        end
      end
    elsif index == @current_index
      div(class: "#{classes} bg-primary text-primary-foreground") { plain(index + 1).to_s }
    else
      div(class: "#{classes} bg-muted text-muted-foreground") { plain(index + 1).to_s }
    end
  end

  def render_connector(index)
    color = index < @current_index ? "bg-primary" : "bg-muted"
    div(class: "w-16 md:w-24 h-1 mx-2 rounded-full #{color}")
  end
end
