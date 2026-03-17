module Profiles
  class EditView < ApplicationView
    def initialize(user:)
      @user = user
    end

    def view_template
      div(class: "max-w-2xl mx-auto fade-in-up") do
        h1(class: "text-3xl font-bold tracking-tight font-serif text-foreground mb-8") { "Edit Profile" }

        render Card do
          render CardContent(class: "p-6") do
            render_errors if @user.errors.any?

            form_with(model: @user, url: profile_path, method: :patch, class: "space-y-6") do |f|
              render FormField do
                render FormFieldLabel(for: "user_name") { "Name" }
                f.text_field :name, required: true, id: "user_name",
                  class: RubyUI::Input.css_class
              end

              render FormField do
                render FormFieldLabel(for: "user_email") { "Email" }
                f.email_field :email, required: true, id: "user_email",
                  class: RubyUI::Input.css_class
              end

              render FormField do
                render FormFieldLabel { "Theme Preference" }
                div(class: "flex gap-4") do
                  %w[light dark].each do |theme|
                    render RadioCardComponent.new(
                      name: "user[preferences][preferred_theme]",
                      value: theme,
                      checked: @user.preferred_theme == theme
                    ) do
                      div(class: "font-medium text-foreground capitalize") { theme }
                    end
                  end
                end
              end

              div(class: "flex justify-end gap-3 pt-6 border-t border-border") do
                link_to "Cancel", profile_path,
                  class: "inline-flex items-center justify-center rounded-lg text-sm font-medium transition-colors hover:bg-accent hover:text-accent-foreground h-9 px-4 py-2"
                f.submit "Save Changes",
                  class: "inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-lg text-sm font-medium transition-colors bg-primary text-primary-foreground shadow-sm hover:bg-primary/90 h-9 px-4 py-2 cursor-pointer"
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
