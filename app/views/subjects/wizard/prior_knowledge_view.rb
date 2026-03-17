module Subjects
  module Wizard
    class PriorKnowledgeView < ApplicationView
      LEVELS = [
        [ 1, "Complete Beginner", "No prior experience" ],
        [ 2, "Some Exposure", "Heard of it, maybe tried once" ],
        [ 3, "Basic Understanding", "Know fundamentals" ],
        [ 4, "Intermediate", "Have practical experience" ],
        [ 5, "Advanced", "Comfortable, want to deepen" ]
      ].freeze

      def initialize(subject:, learning_profile:)
        @subject = subject
        @learning_profile = learning_profile
      end

      def view_template
        div(class: "max-w-2xl mx-auto fade-in-up") do
          render StepProgressComponent.new(current_step: :prior_knowledge)

          render Card do
            render CardHeader do
              render CardTitle(class: "text-2xl") { "What do you already know?" }
              render CardDescription do
                plain "Tell us about your existing knowledge of "
                strong(class: "text-primary") { @subject.title }
                plain "."
              end
            end

            render CardContent do
              form_with(model: @learning_profile, url: subject_wizard_path(@subject, step: :prior_knowledge), method: :patch, class: "space-y-6") do |f|
                render FormField do
                  render FormFieldLabel { "Knowledge Level" }
                  div(class: "grid grid-cols-5 gap-2") do
                    LEVELS.each do |level, label_text, desc|
                      render RadioCardComponent.new(
                        name: "learning_profile[prior_knowledge_level]",
                        value: level,
                        checked: @learning_profile.prior_knowledge_level == level,
                        class_name: "p-3 text-center"
                      ) do
                        div(class: "text-lg font-bold text-foreground") { level.to_s }
                        div(class: "text-xs text-muted-foreground") { label_text }
                      end
                    end
                  end
                end

                render FormField do
                  render FormFieldLabel(for: "learning_profile_prior_knowledge_description") { "Describe your experience (optional)" }
                  f.text_area :prior_knowledge_description, rows: 4, id: "learning_profile_prior_knowledge_description",
                    placeholder: "e.g., I've read a few articles about it, watched some YouTube videos...",
                    class: RubyUI::Textarea.css_class
                end

                div(class: "flex justify-between") do
                  link_to "Back", subject_wizard_path(@subject, step: :learning_goals),
                    class: "inline-flex items-center justify-center rounded-lg text-sm font-medium transition-colors hover:bg-accent hover:text-accent-foreground h-9 px-4 py-2"
                  f.submit "Continue",
                    class: "inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-lg text-sm font-medium transition-colors bg-primary text-primary-foreground shadow-sm hover:bg-primary/90 h-9 px-4 py-2 cursor-pointer"
                end
              end
            end
          end
        end
      end
    end
  end
end
