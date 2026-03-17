module Home
  class ShowView < ApplicationView
    def initialize(user:, undone_homeworks:, done_homeworks:, upcoming_tests:)
      @user = user
      @undone_homeworks = undone_homeworks
      @done_homeworks = done_homeworks
      @upcoming_tests = upcoming_tests
    end

    def view_template
      div(class: "space-y-8 fade-in-up") do
        render_header
        render_upcoming_tests if @upcoming_tests.any?
        render_pending_homework
        render_completed_homework if @done_homeworks.any?
      end
    end

    private

    def render_header
      render PageHeaderComponent.new(title: "Your Learning Journey") do
        link_to new_subject_path, class: "inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-lg text-sm font-medium transition-colors bg-primary text-primary-foreground shadow-sm hover:bg-primary/90 h-9 px-4 py-2" do
          svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-4 w-4") do |s|
            s.line(x1: "12", y1: "5", x2: "12", y2: "19")
            s.line(x1: "5", y1: "12", x2: "19", y2: "12")
          end
          plain "New Subject"
        end
      end
    end

    def render_upcoming_tests
      render Alert(variant: :warning) do
        render AlertTitle { "Upcoming Knowledge Tests" }
        render AlertDescription do
          div(class: "space-y-2 mt-2") do
            @upcoming_tests.each do |test|
              div(class: "flex justify-between items-center") do
                span(class: "font-medium") { test.title }
                span(class: "text-sm") { test.scheduled_for.strftime("%b %d, %Y") }
              end
            end
          end
        end
      end
    end

    def render_pending_homework
      section(class: "space-y-4") do
        h2(class: "text-xl font-semibold tracking-tight font-serif text-foreground") { "Your Homework" }

        if @undone_homeworks.any?
          div(class: "space-y-3") do
            @undone_homeworks.each do |homework|
              render HomeworkCardComponent.new(homework: homework)
            end
          end
        else
          render Card do
            render CardContent(class: "p-6") do
              render EmptyStateComponent.new(
                title: "All caught up!",
                description: "You don't have any pending homework.",
                icon_path: "M22 11.08V12a10 10 0 1 1-5.93-9.14"
              ) do
                link_to "Start a new subject", new_subject_path,
                  class: "inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-lg text-sm font-medium transition-colors bg-secondary text-secondary-foreground shadow-sm hover:bg-secondary/80 h-9 px-4 py-2"
              end
            end
          end
        end
      end
    end

    def render_completed_homework
      section(class: "space-y-4") do
        h2(class: "text-xl font-semibold tracking-tight font-serif text-foreground") { "Recently Completed" }
        div(class: "space-y-3") do
          @done_homeworks.each do |homework|
            render HomeworkCardComponent.new(homework: homework, completed: true)
          end
        end
      end
    end
  end
end
