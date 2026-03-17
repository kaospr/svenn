class NavigationComponent < ApplicationView
  def initialize(user:)
    @user = user
  end

  def view_template
    header(class: "sticky top-0 z-50 w-full border-b border-border/50 bg-background/95 backdrop-blur supports-[backdrop-filter]:bg-background/80") do
      nav(class: "mx-auto flex h-16 max-w-3xl items-center justify-between px-6") do
        render_logo
        render_nav_items
      end
    end
  end

  private

  def render_logo
    link_to root_path, class: "flex items-center gap-2.5 transition-opacity hover:opacity-80" do
      div(class: "flex h-9 w-9 items-center justify-center rounded-lg bg-primary/10") do
        icon("M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z", "M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z", class: "h-5 w-5 text-primary")
      end
      span(class: "font-serif text-xl font-bold tracking-tight text-foreground") { "Tutor" }
    end
  end

  def render_nav_items
    div(class: "flex items-center gap-1") do
      render_nav_link(root_path, "Dashboard", "m3 9 9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z")
      render_nav_link(subjects_path, "Subjects", "M4 19.5v-15A2.5 2.5 0 0 1 6.5 2H20v20H6.5a2.5 2.5 0 0 1 0-5H20")
      render_nav_link(profile_path, "Profile", "M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2")

      button_to session_path, method: :delete, class: "flex items-center gap-2 rounded-lg px-4 py-2 text-sm font-medium text-muted-foreground hover:bg-muted hover:text-foreground transition-all duration-200" do
        icon("M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4", class: "h-4 w-4")
        span(class: "hidden sm:inline") { "Sign Out" }
      end
    end
  end

  def render_nav_link(href, label, icon_path)
    active = request.path == href
    link_to href, class: nav_link_class(active) do
      icon(icon_path, class: "h-4 w-4")
      span(class: "hidden sm:inline") { label }
    end
  end

  def icon(*paths, class: nil)
    svg(
      xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24",
      fill: "none", stroke: "currentColor", stroke_width: "2",
      stroke_linecap: "round", stroke_linejoin: "round",
      class: binding.local_variable_get(:class)
    ) do |s|
      paths.each { |d| s.path(d: d) }
    end
  end

  def nav_link_class(active)
    base = "flex items-center gap-2 rounded-lg px-4 py-2 text-sm font-medium transition-all duration-200"
    if active
      "#{base} bg-primary/10 text-primary"
    else
      "#{base} text-muted-foreground hover:bg-muted hover:text-foreground"
    end
  end
end
