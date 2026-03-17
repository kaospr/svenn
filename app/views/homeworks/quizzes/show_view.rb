module Homeworks
  module Quizzes
    class ShowView < ApplicationView
      def initialize(homework:, quiz:, quiz_attempt:, questions:)
        @homework = homework
        @quiz = quiz
        @quiz_attempt = quiz_attempt
        @questions = questions
      end

      def view_template
        div(class: "max-w-3xl mx-auto fade-in-up") do
          render_nav

          render Card do
            render CardHeader do
              render CardTitle(class: "text-2xl") { "Quiz: #{@homework.title}" }
              render CardDescription { "Answer all questions to complete this homework. Passing score: #{@quiz.passing_score}%" }
            end

            render CardContent do
              form_with(url: submit_homework_quiz_path(@homework), method: :post, class: "space-y-6") do |f|
                @questions.each_with_index do |question, index|
                  render_question(question, index)
                end

                div(class: "flex justify-end pt-6 border-t border-border") do
                  f.submit "Submit Quiz",
                    class: "inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-lg text-sm font-medium transition-colors bg-primary text-primary-foreground shadow-sm hover:bg-primary/90 h-10 px-6 py-2 cursor-pointer"
                end
              end
            end
          end
        end
      end

      private

      def render_nav
        div(class: "mb-6 flex justify-between items-center") do
          link_to homework_reading_path(@homework), class: "inline-flex items-center gap-1 text-sm text-muted-foreground hover:text-foreground transition-colors" do
            svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-4 w-4") do |s|
              s.polyline(points: "15 18 9 12 15 6")
            end
            plain "Back to Reading"
          end

          span(class: "text-sm text-muted-foreground") { "Step 2 of 2: Quiz" }
        end
      end

      def render_question(question, index)
        div(class: "p-5 rounded-lg bg-muted/50") do
          div(class: "flex items-start gap-3 mb-4") do
            span(class: "flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-primary/10 text-primary text-sm font-semibold") do
              plain (index + 1).to_s
            end
            p(class: "text-foreground font-medium flex-1 pt-1") { render MarkdownContentComponent.new(content: question.content, inline: true) }
          end

          div(class: "ml-11 space-y-2") do
            question.answers.ordered.each do |answer|
              label(class: "flex items-center p-3 rounded-lg border border-border bg-card cursor-pointer hover:border-primary/50 transition-colors has-[:checked]:border-primary has-[:checked]:bg-primary/5") do
                radio_button_tag "responses[#{question.id}]", answer.id, false,
                  class: "h-4 w-4 text-primary border-border"
                span(class: "ml-3 text-foreground") { render MarkdownContentComponent.new(content: answer.content, inline: true) }
              end
            end
          end
        end
      end
    end
  end
end
