class HomeworkCardComponent < ApplicationView
  def initialize(homework:, completed: false)
    @homework = homework
    @completed = completed
  end

  def view_template
    wrapper do
      render Card(class: card_class) do
        render CardContent(class: "p-5") do
          div(class: "flex flex-col gap-4") do
            render_header
            render_footer
          end
        end
      end
    end
  end

  private

  def wrapper(&block)
    if @completed
      yield
    else
      link_to homework_path(@homework), class: "block", &block
    end
  end

  def card_class
    base = "group border-border/60 bg-card/80 shadow-none transition-all duration-300 hover:border-border hover:shadow-sm"
    if @completed
      "#{base} opacity-70"
    else
      "#{base} cursor-pointer hover:border-primary/30"
    end
  end

  def render_header
    div(class: "flex items-start justify-between gap-4") do
      div(class: "flex-1 space-y-1.5") do
        div(class: "flex items-center gap-2") do
          render Badge(variant: :outline, class: "border-primary/20 bg-primary/5 text-primary font-normal text-xs") do
            plain @homework.subject.title
          end
          render DifficultyBadgeComponent.new(difficulty: @homework.difficulty)
        end

        h3(class: title_class) { @homework.title }

        if @homework.topic
          p(class: "text-sm text-muted-foreground leading-relaxed") { @homework.topic.name }
        end
      end

      render_status_icon
    end
  end

  def title_class
    base = "font-serif text-lg font-semibold leading-snug text-foreground"
    @completed ? "#{base} line-through decoration-muted-foreground/40" : base
  end

  def render_status_icon
    if @completed
      div(class: "flex h-10 w-10 shrink-0 items-center justify-center rounded-full bg-primary/10") do
        svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-5 w-5 text-primary") do |s|
          s.path(d: "M22 11.08V12a10 10 0 1 1-5.93-9.14")
          s.polyline(points: "22 4 12 14.01 9 11.01")
        end
      end
    else
      div(class: "flex h-10 w-10 shrink-0 items-center justify-center rounded-full bg-muted transition-colors group-hover:bg-primary/10") do
        if @homework.generating?
          svg(class: "animate-spin h-5 w-5 text-muted-foreground", xmlns: "http://www.w3.org/2000/svg", fill: "none", viewbox: "0 0 24 24") do |s|
            s.circle(class: "opacity-25", cx: "12", cy: "12", r: "10", stroke: "currentColor", stroke_width: "4")
            s.path(class: "opacity-75", fill: "currentColor", d: "M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z")
          end
        else
          svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-5 w-5 text-muted-foreground transition-colors group-hover:text-primary") do |s|
            s.line(x1: "5", y1: "12", x2: "19", y2: "12")
            s.polyline(points: "12 5 19 12 12 19")
          end
        end
      end
    end
  end

  def render_footer
    div(class: "flex items-center justify-between gap-4") do
      if @completed
        render_completed_info
      else
        render_pending_info
      end
    end
  end

  def render_pending_info
    div(class: "flex items-center gap-1.5 text-sm text-muted-foreground") do
      svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-3.5 w-3.5") do |s|
        s.circle(cx: "12", cy: "12", r: "10")
        s.polyline(points: "12 6 12 12 16 14")
      end
      span(class: "font-medium") { "#{@homework.estimated_duration_minutes || 15} min" }
    end

    if @homework.generating?
      span(class: "text-xs text-muted-foreground") { "Generating..." }
    end
  end

  def render_completed_info
    div(class: "flex items-center gap-1.5 text-sm text-muted-foreground") do
      svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-3.5 w-3.5") do |s|
        s.rect(width: "18", height: "18", x: "3", y: "4", rx: "2", ry: "2")
        s.line(x1: "16", y1: "2", x2: "16", y2: "6")
        s.line(x1: "8", y1: "2", x2: "8", y2: "6")
        s.line(x1: "3", y1: "10", x2: "21", y2: "10")
      end
      if @homework.completed_at
        span { "Completed #{time_ago_in_words(@homework.completed_at)} ago" }
      else
        span { "Completed" }
      end
    end

    render_quiz_score if @completed && @homework.quiz
  end

  def render_quiz_score
    attempt = @homework.homework_attempts.last&.quiz_attempt
    return unless attempt

    span(class: "text-sm font-semibold #{attempt.passed? ? 'text-primary' : 'text-warning-foreground'}") do
      plain "#{attempt.score&.round}%"
    end
  end
end
