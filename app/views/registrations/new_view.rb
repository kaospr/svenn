module Registrations
  class NewView < ApplicationView
    def initialize(user:)
      @user = user
    end

    def view_template
      div(class: "min-h-[80vh] flex items-center justify-center -mt-10") do
        div(class: "w-full max-w-md") do
          render Card do
            render CardHeader(class: "text-center") do
              div(class: "mx-auto flex h-12 w-12 items-center justify-center rounded-full bg-primary/10 mb-4") do
                svg(xmlns: "http://www.w3.org/2000/svg", viewbox: "0 0 24 24", fill: "none", stroke: "currentColor", stroke_width: "2", stroke_linecap: "round", stroke_linejoin: "round", class: "h-6 w-6 text-primary") do |s|
                  s.path(d: "M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2")
                  s.circle(cx: "9", cy: "7", r: "4")
                  s.line(x1: "19", y1: "8", x2: "19", y2: "14")
                  s.line(x1: "22", y1: "11", x2: "16", y2: "11")
                end
              end
              render CardTitle(class: "text-2xl") { "Create your account" }
              render CardDescription { "Start your personalized learning journey" }
            end

            render CardContent do
              render_errors if @user.errors.any?

              form_with(model: @user, url: registration_path, class: "space-y-4") do |f|
                render FormField do
                  render FormFieldLabel(for: "user_name") { "Name" }
                  f.text_field :name, required: true, autofocus: true, id: "user_name",
                    class: RubyUI::Input.css_class
                end

                render FormField do
                  render FormFieldLabel(for: "user_email") { "Email" }
                  f.email_field :email, required: true, id: "user_email",
                    class: RubyUI::Input.css_class
                end

                render FormField do
                  render FormFieldLabel(for: "user_password") { "Password" }
                  f.password_field :password, required: true, id: "user_password",
                    class: RubyUI::Input.css_class
                end

                render FormField do
                  render FormFieldLabel(for: "user_password_confirmation") { "Confirm Password" }
                  f.password_field :password_confirmation, required: true, id: "user_password_confirmation",
                    class: RubyUI::Input.css_class
                end

                f.submit "Create Account", class: [
                  "w-full inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-lg text-sm font-medium",
                  "transition-colors focus-visible:outline-none focus-visible:ring-1 focus-visible:ring-ring",
                  "disabled:pointer-events-none disabled:opacity-50 cursor-pointer",
                  "bg-primary text-primary-foreground shadow-sm hover:bg-primary/90 h-9 px-4 py-2"
                ].join(" ")
              end
            end

            render CardFooter(class: "justify-center") do
              p(class: "text-sm text-muted-foreground") do
                plain "Already have an account? "
                link_to "Sign in", new_session_path, class: "text-primary font-medium hover:underline underline-offset-4"
              end
            end
          end
        end
      end
    end

    private

    def render_errors
      render Alert(variant: :destructive, class: "mb-4") do
        render AlertDescription do
          ul(class: "list-disc list-inside") do
            @user.errors.full_messages.each do |message|
              li { message }
            end
          end
        end
      end
    end
  end
end
