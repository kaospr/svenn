module Subjects
  module Wizard
    class PaceScheduleView < ApplicationView
      PACES = [
        [ :relaxed, "Relaxed", "1-2 sessions/week", "Perfect for busy schedules" ],
        [ :moderate, "Moderate", "3-4 sessions/week", "Balanced progression" ],
        [ :intensive, "Intensive", "Daily sessions", "Fast-track learning" ]
      ].freeze

      DURATIONS = [ 15, 30, 45, 60 ].freeze

      TIMES = [
        [ :morning, "Morning", "6am - 12pm" ],
        [ :afternoon, "Afternoon", "12pm - 6pm" ],
        [ :evening, "Evening", "6pm - 12am" ]
      ].freeze

      def initialize(subject:, learning_profile:)
        @subject = subject
        @learning_profile = learning_profile
      end

      def view_template
        div(class: "max-w-2xl mx-auto fade-in-up") do
          render StepProgressComponent.new(current_step: :pace_schedule)

          render Card do
            render CardHeader do
              render CardTitle(class: "text-2xl") { "How do you want to learn?" }
              render CardDescription { "Set your learning pace and preferred schedule." }
            end

            render CardContent do
              form_with(model: @learning_profile, url: subject_wizard_path(@subject, step: :pace_schedule), method: :patch, class: "space-y-6") do |f|
                render_pace_selection(f)
                render_duration_selection(f)
                render_time_selection(f)

                div(class: "flex justify-between") do
                  link_to "Back", subject_wizard_path(@subject, step: :prior_knowledge),
                    class: "inline-flex items-center justify-center rounded-lg text-sm font-medium transition-colors hover:bg-accent hover:text-accent-foreground h-9 px-4 py-2"
                  f.submit "Continue",
                    class: "inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-lg text-sm font-medium transition-colors bg-primary text-primary-foreground shadow-sm hover:bg-primary/90 h-9 px-4 py-2 cursor-pointer"
                end
              end
            end
          end
        end
      end

      private

      def render_pace_selection(f)
        render FormField do
          render FormFieldLabel { "Learning Pace" }
          div(class: "grid grid-cols-3 gap-4") do
            PACES.each do |pace, label_text, freq, desc|
              render RadioCardComponent.new(
                name: "learning_profile[pace]",
                value: pace,
                checked: @learning_profile.pace&.to_sym == pace
              ) do
                div(class: "font-semibold text-foreground") { label_text }
                div(class: "text-sm text-primary") { freq }
                div(class: "text-xs text-muted-foreground mt-1") { desc }
              end
            end
          end
        end
      end

      def render_duration_selection(f)
        render FormField do
          render FormFieldLabel { "Session Duration" }
          div(class: "grid grid-cols-4 gap-3") do
            DURATIONS.each do |minutes|
              render RadioCardComponent.new(
                name: "learning_profile[session_duration_minutes]",
                value: minutes,
                checked: @learning_profile.session_duration_minutes == minutes,
                class_name: "p-3 text-center"
              ) do
                div(class: "text-lg font-bold text-foreground") { minutes.to_s }
                div(class: "text-xs text-muted-foreground") { "minutes" }
              end
            end
          end
        end
      end

      def render_time_selection(f)
        render FormField do
          render FormFieldLabel { "Preferred Time (optional)" }
          div(class: "grid grid-cols-3 gap-3") do
            TIMES.each do |time, label_text, range|
              render RadioCardComponent.new(
                name: "learning_profile[schedule][preferred_time]",
                value: time,
                checked: @learning_profile.preferred_time&.to_sym == time,
                class_name: "p-3 text-center"
              ) do
                div(class: "font-medium text-foreground") { label_text }
                div(class: "text-xs text-muted-foreground") { range }
              end
            end
          end
        end
      end
    end
  end
end
