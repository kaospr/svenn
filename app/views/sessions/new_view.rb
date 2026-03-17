module Sessions
  class NewView < ApplicationView
    def view_template
      div(class: "min-h-[80vh] flex items-center justify-center -mt-10") do
        div(class: "w-full max-w-md") do
          render Card do
            render CardHeader(class: "text-center") do
              div(class: "mx-auto flex h-12 w-12 items-center justify-center rounded-full bg-primary/10 mb-4") do
                svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-6 w-6 text-primary") do |s|
                  s.path(d: "M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z")
                  s.path(d: "M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z")
                end
              end
              render CardTitle(class: "text-2xl") { "Sign in to Tutor" }
              render CardDescription { "Welcome back to your learning journey" }
            end

            render CardContent do
              form_with(url: session_path, class: "space-y-4") do |f|
                render FormField do
                  render FormFieldLabel(for: "email") { "Email" }
                  f.email_field :email, required: true, autofocus: true, id: "email",
                    class: RubyUI::Input.css_class
                end

                render FormField do
                  render FormFieldLabel(for: "password") { "Password" }
                  f.password_field :password, required: true, id: "password",
                    class: RubyUI::Input.css_class
                end

                f.submit "Sign In", class: [
                  "w-full inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-lg text-sm font-medium",
                  "transition-colors focus-visible:outline-none focus-visible:ring-1 focus-visible:ring-ring",
                  "disabled:pointer-events-none disabled:opacity-50 cursor-pointer",
                  "bg-primary text-primary-foreground shadow-sm hover:bg-primary/90 h-9 px-4 py-2"
                ].join(" ")
              end
            end

            render CardFooter(class: "justify-center") do
              p(class: "text-sm text-muted-foreground") do
                plain "Don't have an account? "
                link_to "Sign up", new_registration_path, class: "text-primary font-medium hover:underline underline-offset-4"
              end
            end
          end
        end
      end
    end
  end
end
