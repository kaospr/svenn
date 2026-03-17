module Subjects
  class ShowView < ApplicationView
    def initialize(subject:, recent_homeworks:, learning_goals:, topics:)
      @subject = subject
      @recent_homeworks = recent_homeworks
      @learning_goals = learning_goals
      @topics = topics
    end

    def view_template
      div(class: "space-y-8 fade-in-up") do
        render_header
        render_content
      end
    end

    private

    def render_header
      div(class: "flex justify-between items-start") do
        div do
          div(class: "flex items-center gap-3 mb-2") do
            h1(class: "text-3xl font-bold tracking-tight font-serif text-foreground") { @subject.title }
            render StatusBadgeComponent.new(status: @subject.status)
          end
          if @subject.description.present?
            p(class: "text-muted-foreground") { @subject.description }
          end
        end

        div(class: "flex items-center gap-2") do
          render_action_buttons
        end
      end
    end

    def render_action_buttons
      if @subject.active?
        button_to pause_subject_path(@subject), method: :post,
          class: "inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-lg text-sm font-medium transition-colors border border-input bg-background shadow-sm hover:bg-accent hover:text-accent-foreground h-9 px-4 py-2" do
          plain "Pause"
        end
      elsif @subject.paused?
        button_to resume_subject_path(@subject), method: :post,
          class: "inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-lg text-sm font-medium transition-colors bg-primary text-primary-foreground shadow-sm hover:bg-primary/90 h-9 px-4 py-2" do
          plain "Resume"
        end
      end

      link_to edit_subject_path(@subject),
        class: "inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-lg text-sm font-medium transition-colors hover:bg-accent hover:text-accent-foreground h-9 w-9" do
        svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-4 w-4") do |s|
          s.path(d: "M17 3a2.85 2.83 0 1 1 4 4L7.5 20.5 2 22l1.5-5.5Z")
          s.path(d: "m15 5 4 4")
        end
      end
    end

    def render_content
      div(class: "grid grid-cols-1 lg:grid-cols-3 gap-6") do
        div(class: "lg:col-span-2 space-y-6") do
          render_recent_homework
          render_topics if @topics.any?
        end

        div(class: "space-y-6") do
          render_learning_goals if @learning_goals.any?
          render_learning_profile if @subject.learning_profile
        end
      end
    end

    def render_recent_homework
      render Card do
        render CardHeader do
          render CardTitle { "Recent Homework" }
        end
        render CardContent do
          if @recent_homeworks.any?
            div(class: "space-y-3") do
              @recent_homeworks.each do |homework|
                div(class: "flex items-center justify-between p-3 rounded-lg bg-muted/50") do
                  div do
                    h4(class: "font-medium text-foreground") { homework.title }
                    p(class: "text-sm text-muted-foreground") do
                      plain "#{homework.scheduled_for.strftime('%b %d')} - #{homework.status.humanize}"
                    end
                  end
                  if homework.pending? || homework.in_progress?
                    link_to homework_path(homework), class: "text-primary text-sm font-medium hover:underline underline-offset-4" do
                      plain homework.in_progress? ? "Continue" : "Start"
                    end
                  end
                end
              end
            end
          else
            p(class: "text-muted-foreground") { "No homework yet. Your first assignment is being prepared!" }
          end
        end
      end
    end

    def render_topics
      render Card do
        render CardHeader do
          render CardTitle { "Topics" }
        end
        render CardContent do
          div(class: "space-y-2") do
            @topics.each do |topic|
              div(class: "flex items-center justify-between p-3 rounded-lg bg-muted/50") do
                span(class: "font-medium text-foreground") { topic.name }
                render MasteryBadgeComponent.new(level: topic.mastery_level)
              end
            end
          end
        end
      end
    end

    def render_learning_goals
      render Card do
        render CardHeader do
          render CardTitle { "Learning Goals" }
        end
        render CardContent do
          div(class: "space-y-3") do
            @learning_goals.each do |goal|
              div(class: "flex items-start gap-3") do
                div(class: "mt-0.5") do
                  if goal.achieved?
                    svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-5 w-5 text-primary") do |s|
                      s.path(d: "M22 11.08V12a10 10 0 1 1-5.93-9.14")
                      s.polyline(points: "22 4 12 14.01 9 11.01")
                    end
                  else
                    div(class: "h-5 w-5 rounded-full border-2 border-border")
                  end
                end

                div(class: "flex-1") do
                  p(class: "text-foreground #{goal.achieved? ? 'line-through text-muted-foreground' : ''}") do
                    plain goal.description
                  end
                  if goal.progress_percentage > 0
                    div(class: "mt-1.5") do
                      render Progress(value: goal.progress_percentage, class: "h-1.5")
                    end
                  end
                end
              end
            end
          end
        end
      end
    end

    def render_learning_profile
      profile = @subject.learning_profile
      render Card do
        render CardHeader do
          render CardTitle { "Learning Profile" }
        end
        render CardContent do
          dl(class: "space-y-3 text-sm") do
            render_profile_item("Pace", profile.pace.capitalize)
            render_profile_item("Session Duration", "#{profile.session_duration_minutes} minutes")
            render_profile_item("Learning Style", profile.learning_style&.humanize || "Not set")
          end
        end
      end
    end

    def render_profile_item(label, value)
      div do
        dt(class: "text-muted-foreground") { label }
        dd(class: "font-medium text-foreground") { value }
      end
    end
  end
end
