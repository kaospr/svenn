module Homeworks
  module Readings
    class ShowView < ApplicationView
      def initialize(homework:, reading_content:)
        @homework = homework
        @reading_content = reading_content
      end

      def view_template
        div(class: "max-w-3xl mx-auto fade-in-up") do
          render_nav
          render_article
        end
      end

      private

      def render_nav
        div(class: "mb-6 flex justify-between items-center") do
          link_to homework_path(@homework), class: "inline-flex items-center gap-1 text-sm text-muted-foreground hover:text-foreground transition-colors" do
            svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-4 w-4") do |s|
              s.polyline(points: "15 18 9 12 15 6")
            end
            plain "Back"
          end

          span(class: "text-sm text-muted-foreground") { "Step 1 of #{@homework.quiz ? 2 : 1}: Reading" }
        end
      end

      def render_article
        render Card do
          render CardHeader(class: "pb-8 border-b border-border") do
            render CardTitle(class: "text-2xl") { @homework.title }
            div(class: "flex items-center gap-1.5 text-sm text-muted-foreground mt-2") do
              svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-4 w-4") do |s|
                s.circle(cx: "12", cy: "12", r: "10")
                s.polyline(points: "12 6 12 12 16 14")
              end
              span { "#{@reading_content&.estimated_read_time_minutes || 10} min read" }
            end
          end

          render CardContent(class: "pt-8") do
            render MarkdownContentComponent.new(content: @reading_content&.content || "Content is being prepared...")

            render_footer
          end
        end
      end

      def render_footer
        div(class: "mt-12 pt-8 border-t border-border") do
          div(class: "flex justify-between items-center") do
            if @reading_content&.key_concepts&.any?
              div(class: "text-sm text-muted-foreground") do
                strong { "Key concepts: " }
                plain @reading_content.key_concepts.join(", ")
              end
            else
              div
            end

            button_to complete_homework_reading_path(@homework), method: :post,
              class: "inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-lg text-sm font-medium transition-colors bg-primary text-primary-foreground shadow-sm hover:bg-primary/90 h-10 px-6 py-2" do
              plain(@homework.quiz ? "Continue to Quiz" : "Complete")
              svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-4 w-4") do |s|
                s.line(x1: "5", y1: "12", x2: "19", y2: "12")
                s.polyline(points: "12 5 19 12 12 19")
              end
            end
          end
        end
      end
    end
  end
end
