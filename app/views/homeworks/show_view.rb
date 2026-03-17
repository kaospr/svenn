module Homeworks
  class ShowView < ApplicationView
    def initialize(homework:, reading_content:, quiz:, attempt:)
      @homework = homework
      @reading_content = reading_content
      @quiz = quiz
      @attempt = attempt
    end

    def view_template
      div(class: "max-w-3xl mx-auto fade-in-up") do
        render_back_link
        render Card do
          render CardHeader do
            div(class: "mb-2") do
              render DifficultyBadgeComponent.new(difficulty: @homework.difficulty)
            end
            render CardTitle(class: "text-2xl") { @homework.title }
            render CardDescription do
              plain @homework.subject.title
              if @homework.topic
                plain " \u00B7 #{@homework.topic.name}"
              end
            end
          end

          render CardContent do
            render_meta
            if @homework.generating?
              render_loading
            else
              render_sections
              render_start_button
            end
          end
        end
      end
    end

    private

    def render_back_link
      div(class: "mb-6") do
        link_to root_path, class: "inline-flex items-center gap-1 text-sm text-muted-foreground hover:text-foreground transition-colors" do
          svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-4 w-4") do |s|
            s.polyline(points: "15 18 9 12 15 6")
          end
          plain "Back to Home"
        end
      end
    end

    def render_meta
      div(class: "flex items-center gap-6 text-sm text-muted-foreground mb-6") do
        render_meta_item("M12 6v6h4.5m4.5 0a9 9 0 1 1-18 0 9 9 0 0 1 18 0Z", "#{@homework.estimated_duration_minutes || 15} minutes")
        if @reading_content
          render_meta_item("M12 6.042A8.967 8.967 0 0 0 6 3.75c-1.052 0-2.062.18-3 .512v14.25A8.987 8.987 0 0 1 6 18c2.305 0 4.408.867 6 2.292m0-14.25a8.966 8.966 0 0 1 6-2.292c1.052 0 2.062.18 3 .512v14.25A8.987 8.987 0 0 0 18 18a8.967 8.967 0 0 0-6 2.292m0-14.25v14.25", "#{@reading_content.estimated_read_time_minutes || 10} min read")
        end
        if @quiz
          render_meta_item("M9 12h3.75M9 15h3.75M9 18h3.75m3 .75H18a2.25 2.25 0 0 0 2.25-2.25V6.108c0-1.135-.845-2.098-1.976-2.192a48.424 48.424 0 0 0-1.123-.08m-5.801 0c-.065.21-.1.433-.1.664 0 .414.336.75.75.75h4.5a.75.75 0 0 0 .75-.75 2.25 2.25 0 0 0-.1-.664m-5.8 0A2.251 2.251 0 0 1 13.5 2.25H15c1.012 0 1.867.668 2.15 1.586m-5.8 0c-.376.023-.75.05-1.124.08C9.095 4.01 8.25 4.973 8.25 6.108V8.25m0 0H4.875c-.621 0-1.125.504-1.125 1.125v11.25c0 .621.504 1.125 1.125 1.125h9.75c.621 0 1.125-.504 1.125-1.125V9.375c0-.621-.504-1.125-1.125-1.125H8.25ZM6.75 12h.008v.008H6.75V12Zm0 3h.008v.008H6.75V15Zm0 3h.008v.008H6.75V18Z", "#{@quiz.questions.size} questions")
        end
      end
    end

    def render_meta_item(icon_path, text)
      div(class: "flex items-center gap-1.5") do
        svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "1.5", stroke_linecap: "round", stroke_linejoin: "round", class: "h-4 w-4") do |s|
          s.path(d: icon_path)
        end
        span { text }
      end
    end

    def render_loading
      div(class: "text-center py-8") do
        svg(class: "animate-spin mx-auto h-8 w-8 text-primary", xmlns: "http://www.w3.org/2000/svg", fill: "none", viewbox: "0 0 24 24") do |s|
          s.circle(class: "opacity-25", cx: "12", cy: "12", r: "10", stroke: "currentColor", stroke_width: "4")
          s.path(class: "opacity-75", fill: "currentColor", d: "M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z")
        end
        p(class: "mt-4 text-muted-foreground") { "Content is being generated..." }
      end
    end

    def render_sections
      div(class: "space-y-4") do
        if @reading_content
          div(class: "p-4 rounded-lg bg-muted/50") do
            h3(class: "font-semibold text-foreground mb-1") { "Reading Material" }
            p(class: "text-sm text-muted-foreground") { "Learn the concepts through our curated reading material." }
          end
        end

        if @quiz
          div(class: "p-4 rounded-lg bg-muted/50") do
            h3(class: "font-semibold text-foreground mb-1") { "Quiz" }
            p(class: "text-sm text-muted-foreground") do
              plain "Test your understanding with #{@quiz.questions.size} questions. Passing score: #{@quiz.passing_score}%"
            end
          end
        end
      end
    end

    def render_start_button
      div(class: "mt-8 flex justify-center") do
        button_to start_homework_path(@homework), method: :post,
          class: "inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-lg text-sm font-medium transition-colors bg-primary text-primary-foreground shadow-sm hover:bg-primary/90 h-10 px-6 py-2" do
          plain "Start Homework"
          svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-4 w-4") do |s|
            s.line(x1: "5", y1: "12", x2: "19", y2: "12")
            s.polyline(points: "12 5 19 12 12 19")
          end
        end
      end
    end
  end
end
