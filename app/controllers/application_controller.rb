class ApplicationController < ActionController::Base
  include Authentication
  include Pundit::Authorization

  allow_browser versions: :modern
  stale_when_importmap_changes

  before_action :set_theme

  private

  def set_theme
    @theme = current_user&.preferred_theme || "light"
  end
end
