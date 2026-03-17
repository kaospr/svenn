module Subjects
  module Wizard
    class LearningGoalsView < ApplicationView
      def initialize(subject:, learning_profile:)
        @subject = subject
        @learning_profile = learning_profile
      end

      def view_template
        div(class: "max-w-2xl mx-auto fade-in-up") do
          render StepProgressComponent.new(current_step: :learning_goals)

          render Card do
            render CardHeader do
              render CardTitle(class: "text-2xl") { "What do you want to learn?" }
              render CardDescription do
                plain "Learning "
                strong(class: "text-primary") { @subject.title }
                plain ". Define your learning goals to help us create a personalized curriculum."
              end
            end

            render CardContent do
              form_with(url: subject_wizard_path(@subject, step: :learning_goals), method: :patch, class: "space-y-6") do |f|
                div(id: "goals-container", class: "space-y-3", data: { controller: "dynamic-fields" }) do
                  if @subject.learning_goals.any?
                    @subject.learning_goals.each do |goal|
                      render_goal_input(goal.description)
                    end
                  else
                    3.times { render_goal_input }
                  end
                end

                p(class: "text-sm text-muted-foreground") { "Leave any fields blank if you don't need them." }

                div(class: "flex justify-end") do
                  f.submit "Continue",
                    class: "inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-lg text-sm font-medium transition-colors bg-primary text-primary-foreground shadow-sm hover:bg-primary/90 h-9 px-4 py-2 cursor-pointer"
                end
              end
            end
          end
        end
      end

      private

      def render_goal_input(value = nil)
        div(class: "flex items-center gap-2") do
          input(
            type: "text",
            name: "learning_goals[]",
            value: value,
            class: RubyUI::Input.css_class,
            placeholder: "e.g., Understand the basics of..."
          )
        end
      end
    end
  end
end
