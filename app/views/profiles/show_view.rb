module Profiles
  class ShowView < ApplicationView
    def initialize(user:, subjects:, overall_stats:)
      @user = user
      @subjects = subjects
      @overall_stats = overall_stats
    end

    def view_template
      div(class: "space-y-8 fade-in-up") do
        render_header
        render_user_card_and_stats
        render_subjects if @subjects.any?
      end
    end

    private

    def render_header
      render PageHeaderComponent.new(title: "Your Profile") do
        link_to edit_profile_path, class: "inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-lg text-sm font-medium transition-colors border border-input bg-background shadow-sm hover:bg-accent hover:text-accent-foreground h-9 px-4 py-2" do
          plain "Edit Profile"
        end
      end
    end

    def render_user_card_and_stats
      div(class: "grid grid-cols-1 md:grid-cols-3 gap-4") do
        render Card do
          render CardContent(class: "p-6") do
            div(class: "flex items-center gap-4") do
              render Avatar(class: "h-16 w-16") do
                render AvatarFallback(class: "text-2xl") { @user.name[0].upcase }
              end
              div do
                h2(class: "text-xl font-semibold font-serif text-foreground") { @user.name }
                p(class: "text-muted-foreground") { @user.email }
              end
            end
          end
        end

        div(class: "md:col-span-2 grid grid-cols-2 md:grid-cols-4 gap-3") do
          render_stat("Subjects", @overall_stats[:total_subjects], "text-primary")
          render_stat("Completed", @overall_stats[:completed_homeworks], "text-success")
          render_stat("#{(@overall_stats[:total_learning_minutes] / 60.0).round(1)}h", nil, "text-chart-3", label: "Learning Time")
          render_stat("#{@overall_stats[:average_quiz_score]}%", nil, "text-chart-4", label: "Avg Quiz Score")
        end
      end
    end

    def render_stat(value, count = nil, color_class = "text-primary", label: nil)
      render Card do
        render CardContent(class: "p-4 text-center") do
          div(class: "text-3xl font-bold #{color_class}") { count ? count.to_s : value.to_s }
          div(class: "text-sm text-muted-foreground") { label || value }
        end
      end
    end

    def render_subjects
      render Card do
        render CardHeader do
          render CardTitle { "Your Subjects" }
        end
        render CardContent do
          div(class: "space-y-3") do
            @subjects.each do |subject|
              render_subject_row(subject)
            end
          end
        end
      end
    end

    def render_subject_row(subject)
      div(class: "flex items-center justify-between p-4 rounded-lg bg-muted/50") do
        div(class: "flex-1") do
          div(class: "flex items-center gap-2") do
            h3(class: "font-medium text-foreground") { subject.title }
            render StatusBadgeComponent.new(status: subject.status)
          end
          div(class: "mt-1 text-sm text-muted-foreground") do
            plain "#{subject.topics.size} topics \u00B7 #{subject.learning_goals.size} goals"
          end
        end

        if subject.learning_profile
          div(class: "text-right text-sm text-muted-foreground hidden md:block") do
            div(class: "capitalize") { "#{subject.learning_profile.pace} pace" }
            div { "#{subject.learning_profile.session_duration_minutes} min sessions" }
          end
        end

        link_to subject_path(subject), class: "ml-4 text-primary hover:text-primary/80 transition-colors" do
          svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-5 w-5") do |s|
            s.polyline(points: "9 18 15 12 9 6")
          end
        end
      end
    end
  end
end
