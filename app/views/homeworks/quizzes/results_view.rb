module Homeworks
  module Quizzes
    class ResultsView < ApplicationView
      def initialize(homework:, quiz_attempt:, responses:)
        @homework = homework
        @quiz_attempt = quiz_attempt
        @responses = responses
      end

      def view_template
        div(class: "max-w-3xl mx-auto fade-in-up") do
          render Card(class: "overflow-hidden") do
            render_score_header
            render_responses
          end
        end
      end

      private

      def render_score_header
        bg_class = @quiz_attempt.passed? ? "bg-success/10" : "bg-warning/10"
        div(class: "p-8 text-center #{bg_class}") do
          render_result_icon
          render_result_text
          render_score
        end
      end

      def render_result_icon
        if @quiz_attempt.passed?
          div(class: "mx-auto flex h-16 w-16 items-center justify-center rounded-full bg-success/20 mb-4") do
            svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-8 w-8 text-success") do |s|
              s.polyline(points: "20 6 9 17 4 12")
            end
          end
        else
          div(class: "mx-auto flex h-16 w-16 items-center justify-center rounded-full bg-warning/20 mb-4") do
            svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-8 w-8 text-warning") do |s|
              s.path(d: "m21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3Z")
              s.line(x1: "12", y1: "9", x2: "12", y2: "13")
              s.line(x1: "12", y1: "17", x2: "12.01", y2: "17")
            end
          end
        end
      end

      def render_result_text
        if @quiz_attempt.passed?
          h1(class: "text-2xl font-bold font-serif text-foreground mb-1") { "Great Job!" }
          p(class: "text-primary") { "You passed the quiz!" }
        else
          h1(class: "text-2xl font-bold font-serif text-foreground mb-1") { "Keep Learning!" }
          p(class: "text-warning-foreground") { "Review the material and try again." }
        end
      end

      def render_score
        div(class: "mt-6") do
          color = @quiz_attempt.passed? ? "text-primary" : "text-warning"
          div(class: "text-5xl font-bold #{color}") { "#{@quiz_attempt.score.round}%" }
          p(class: "text-sm text-muted-foreground mt-1") { "Passing score: #{@quiz_attempt.quiz.passing_score}%" }
        end
      end

      def render_responses
        div(class: "p-8") do
          h2(class: "text-xl font-semibold font-serif text-foreground mb-6") { "Review Your Answers" }

          div(class: "space-y-4") do
            @responses.each do |response|
              render_response(response)
            end
          end

          div(class: "mt-8 flex justify-center") do
            link_to root_path, class: "inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-lg text-sm font-medium transition-colors bg-primary text-primary-foreground shadow-sm hover:bg-primary/90 h-10 px-6 py-2" do
              plain "Back to Home"
            end
          end
        end
      end

      def render_response(response)
        bg = response.is_correct ? "bg-success/5 border-success/20" : "bg-destructive/5 border-destructive/20"
        div(class: "p-4 rounded-lg border #{bg}") do
          div(class: "flex items-start gap-3 mb-3") do
            render_response_icon(response.is_correct)
            p(class: "text-foreground font-medium") { render MarkdownContentComponent.new(content: response.question.content, inline: true) }
          end

          div(class: "ml-9 space-y-1 text-sm") do
            p do
              span(class: "text-muted-foreground") { "Your answer: " }
              color = response.is_correct ? "text-success" : "text-destructive"
              if response.selected_answer
                span(class: color) { render MarkdownContentComponent.new(content: response.selected_answer.content, inline: true) }
              else
                span(class: color) { "No answer selected" }
              end
            end

            unless response.is_correct
              p do
                span(class: "text-muted-foreground") { "Correct answer: " }
                span(class: "text-success") { render MarkdownContentComponent.new(content: response.question.correct_answer&.content, inline: true) }
              end
            end

            if response.question.explanation.present?
              div(class: "text-muted-foreground italic mt-2") do
                render MarkdownContentComponent.new(content: response.question.explanation)
              end
            end
          end
        end
      end

      def render_response_icon(correct)
        if correct
          span(class: "flex h-6 w-6 shrink-0 items-center justify-center rounded-full bg-success/20 text-success") do
            svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-4 w-4") do |s|
              s.polyline(points: "20 6 9 17 4 12")
            end
          end
        else
          span(class: "flex h-6 w-6 shrink-0 items-center justify-center rounded-full bg-destructive/20 text-destructive") do
            svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-4 w-4") do |s|
              s.line(x1: "18", y1: "6", x2: "6", y2: "18")
              s.line(x1: "6", y1: "6", x2: "18", y2: "18")
            end
          end
        end
      end
    end
  end
end
