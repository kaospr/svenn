module Subjects
  class EditView < ApplicationView
    def initialize(subject:)
      @subject = subject
    end

    def view_template
      div(class: "max-w-2xl mx-auto fade-in-up") do
        h1(class: "text-3xl font-bold tracking-tight font-serif text-foreground mb-8") { "Edit Subject" }

        render Card do
          render CardContent(class: "p-6") do
            render_errors if @subject.errors.any?

            form_with(model: @subject, class: "space-y-6") do |f|
              render FormField do
                render FormFieldLabel(for: "subject_title") { "Title" }
                f.text_field :title, required: true, id: "subject_title",
                  class: RubyUI::Input.css_class
              end

              render FormField do
                render FormFieldLabel(for: "subject_description") { "Description" }
                f.text_area :description, rows: 3, id: "subject_description",
                  class: RubyUI::Textarea.css_class
              end

              div(class: "flex justify-between") do
                link_to "Delete Subject", subject_path(@subject), data: {
                  turbo_method: :delete,
                  turbo_confirm: "Are you sure you want to delete this subject? This cannot be undone."
                }, class: "text-destructive hover:text-destructive/80 text-sm font-medium"

                div(class: "flex gap-3") do
                  link_to "Cancel", subject_path(@subject),
                    class: "inline-flex items-center justify-center rounded-lg text-sm font-medium transition-colors hover:bg-accent hover:text-accent-foreground h-9 px-4 py-2"
                  f.submit "Save Changes",
                    class: "inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-lg text-sm font-medium transition-colors bg-primary text-primary-foreground shadow-sm hover:bg-primary/90 h-9 px-4 py-2 cursor-pointer"
                end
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
            @subject.errors.full_messages.each do |message|
              li { message }
            end
          end
        end
      end
    end
  end
end
