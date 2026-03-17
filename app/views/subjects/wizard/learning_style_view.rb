module Subjects
  module Wizard
    class LearningStyleView < ApplicationView
      STYLES = [
        [ :visual, "Visual", "Learn through diagrams, charts, and images",
          "M15 12a3 3 0 1 1-6 0 3 3 0 0 1 6 0Z M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7Z" ],
        [ :reading_writing, "Reading/Writing", "Learn through text, notes, and written explanations",
          "M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z" ],
        [ :auditory, "Auditory", "Learn through discussions and verbal explanations",
          "M12 18.5a6 6 0 0 0 9-5.197M12 18.5V22m0-3.5a6 6 0 0 1-9-5.197M12 1a3 3 0 0 0-3 3v8a3 3 0 0 0 6 0V4a3 3 0 0 0-3-3Z" ],
        [ :kinesthetic, "Hands-on", "Learn through practice and interactive exercises",
          "M9.663 17h4.673M12 3v1m6.364 1.636-.707.707M21 12h-1M4 12H3m3.343-5.657-.707-.707m2.828 9.9a5 5 0 1 1 7.072 0l-.548.547A3.374 3.374 0 0 0 14 18.469V19a2 2 0 1 1-4 0v-.531c0-.895-.356-1.754-.988-2.386l-.548-.547Z" ]
      ].freeze

      def initialize(subject:, learning_profile:)
        @subject = subject
        @learning_profile = learning_profile
      end

      def view_template
        div(class: "max-w-2xl mx-auto fade-in-up") do
          render StepProgressComponent.new(current_step: :learning_style)

          render Card do
            render CardHeader do
              render CardTitle(class: "text-2xl") { "How do you learn best?" }
              render CardDescription { "Select your preferred learning style to customize your content." }
            end

            render CardContent do
              form_with(model: @learning_profile, url: subject_wizard_path(@subject, step: :learning_style), method: :patch, class: "space-y-6") do |f|
                div(class: "grid grid-cols-1 md:grid-cols-2 gap-4") do
                  STYLES.each do |style, label_text, desc, icon_path|
                    render RadioCardComponent.new(
                      name: "learning_profile[learning_style]",
                      value: style,
                      checked: @learning_profile.learning_style&.to_sym == style
                    ) do
                      div(class: "flex items-center gap-3") do
                        div(class: "flex h-10 w-10 shrink-0 items-center justify-center rounded-lg bg-primary/10") do
                          svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-5 w-5 text-primary") do |s|
                            s.path(d: icon_path)
                          end
                        end
                        div do
                          div(class: "font-semibold text-foreground") { label_text }
                          div(class: "text-sm text-muted-foreground") { desc }
                        end
                      end
                    end
                  end
                end

                div(class: "flex justify-between") do
                  link_to "Back", subject_wizard_path(@subject, step: :pace_schedule),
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
