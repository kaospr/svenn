module Subjects
  module Wizard
    class ReviewView < ApplicationView
      def initialize(subject:, learning_profile:)
        @subject = subject
        @learning_profile = learning_profile
      end

      def view_template
        div(class: "max-w-2xl mx-auto fade-in-up") do
          render StepProgressComponent.new(current_step: :review)

          render Card do
            render CardHeader do
              render CardTitle(class: "text-2xl") { "Review Your Setup" }
              render CardDescription { "Let's confirm everything looks right before we create your personalized curriculum." }
            end

            render CardContent do
              div(class: "space-y-6") do
                render_section("Subject") do
                  p(class: "text-lg font-semibold text-foreground") { @subject.title }
                  if @subject.description.present?
                    p(class: "text-muted-foreground mt-1") { @subject.description }
                  end
                end

                render_goals if @subject.learning_goals.any?

                render_section("Prior Knowledge") do
                  p(class: "text-foreground") do
                    plain "Level #{@learning_profile.prior_knowledge_level || 1}/5"
                    if @learning_profile.prior_knowledge_description.present?
                      plain " - #{@learning_profile.prior_knowledge_description}"
                    end
                  end
                end

                render_section("Learning Schedule") do
                  p(class: "text-foreground") do
                    span(class: "capitalize") { @learning_profile.pace || "moderate" }
                    plain " pace, #{@learning_profile.session_duration_minutes || 30} minutes per session"
                    if @learning_profile.preferred_time.present?
                      plain " (#{@learning_profile.preferred_time} preferred)"
                    end
                  end
                end

                div do
                  h3(class: "text-sm font-medium text-muted-foreground mb-2") { "Learning Style" }
                  p(class: "text-foreground capitalize") { @learning_profile.learning_style&.humanize || "Reading/Writing" }
                end
              end

              form_with(model: @learning_profile, url: subject_wizard_path(@subject, step: :review), method: :patch, class: "mt-6") do |f|
                div(class: "flex justify-between") do
                  link_to "Back", subject_wizard_path(@subject, step: :learning_style),
                    class: "inline-flex items-center justify-center rounded-lg text-sm font-medium transition-colors hover:bg-accent hover:text-accent-foreground h-9 px-4 py-2"
                  f.submit "Start Learning!",
                    class: "inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-lg text-sm font-medium transition-colors bg-primary text-primary-foreground shadow-sm hover:bg-primary/90 h-9 px-4 py-2 cursor-pointer"
                end
              end
            end
          end
        end
      end

      private

      def render_section(title, &block)
        div(class: "pb-4 border-b border-border") do
          h3(class: "text-sm font-medium text-muted-foreground mb-2") { title }
          yield
        end
      end

      def render_goals
        render_section("Learning Goals") do
          ul(class: "space-y-1") do
            @subject.learning_goals.each do |goal|
              li(class: "flex items-center gap-2 text-foreground") do
                svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-4 w-4 text-primary shrink-0") do |s|
                  s.polyline(points: "20 6 9 17 4 12")
                end
                plain goal.description
              end
            end
          end
        end
      end
    end
  end
end
