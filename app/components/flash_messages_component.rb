class FlashMessagesComponent < ApplicationView
  def view_template
    div(class: "mx-auto max-w-3xl px-6") do
      if flash[:notice]
        render Alert(variant: :success, class: "mt-4") do
          AlertDescription { flash[:notice] }
        end
      end

      if flash[:alert]
        render Alert(variant: :destructive, class: "mt-4") do
          AlertDescription { flash[:alert] }
        end
      end
    end
  end
end
