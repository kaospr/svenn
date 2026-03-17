module Subjects
  class IndexView < ApplicationView
    def initialize(subjects:)
      @subjects = subjects
    end

    def view_template
      div(class: "space-y-6 fade-in-up") do
        render_header
        @subjects.any? ? render_grid : render_empty
      end
    end

    private

    def render_header
      render PageHeaderComponent.new(title: "Your Subjects") do
        link_to new_subject_path, class: "inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-lg text-sm font-medium transition-colors bg-primary text-primary-foreground shadow-sm hover:bg-primary/90 h-9 px-4 py-2" do
          svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-4 w-4") do |s|
            s.line(x1: "12", y1: "5", x2: "12", y2: "19")
            s.line(x1: "5", y1: "12", x2: "19", y2: "12")
          end
          plain "New Subject"
        end
      end
    end

    def render_grid
      div(class: "grid grid-cols-1 md:grid-cols-2 gap-4") do
        @subjects.each do |subject|
          render_subject_card(subject)
        end
      end
    end

    def render_subject_card(subject)
      link_to subject_path(subject), class: "block" do
        render Card(class: "group hover:border-primary/30 hover:shadow-sm transition-all duration-300") do
          render CardHeader do
            div(class: "flex justify-between items-start") do
              render CardTitle { subject.title }
              render StatusBadgeComponent.new(status: subject.status)
            end
            if subject.description.present?
              render CardDescription(class: "line-clamp-2") { subject.description }
            end
          end

          render CardContent do
            div(class: "flex items-center justify-between text-sm text-muted-foreground") do
              span { "#{subject.topics.size} topics" }
              span { "#{subject.learning_goals.size} goals" }
            end

            if subject.active? && subject.learning_profile
              render Separator(class: "my-3")
              div(class: "flex items-center gap-1.5 text-sm text-muted-foreground") do
                svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-4 w-4") do |s|
                  s.circle(cx: "12", cy: "12", r: "10")
                  s.polyline(points: "12 6 12 12 16 14")
                end
                span { "#{subject.learning_profile.pace.humanize} pace" }
              end
            end
          end
        end
      end
    end

    def render_empty
      render Card do
        render CardContent(class: "p-6") do
          render EmptyStateComponent.new(
            title: "No subjects yet",
            description: "Get started by creating your first learning subject.",
            icon_path: "M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"
          ) do
            link_to new_subject_path, class: "inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-lg text-sm font-medium transition-colors bg-secondary text-secondary-foreground shadow-sm hover:bg-secondary/80 h-9 px-4 py-2" do
              plain "Create your first subject"
            end
          end
        end
      end
    end
  end
end
