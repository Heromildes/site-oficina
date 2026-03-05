class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Devise authentication - skip for devise controllers
  before_action :authenticate_user!, unless: :devise_controller?

  after_action :set_csrf_cookie

  # Helper methods
  helper_method :current_user, :user_signed_in?, :admin?, :has_permission?

  protected

  def admin?
    current_user&.admin?
  end

  def require_admin
    unless admin?
      redirect_to root_path, alert: 'Acesso negado. Requer permissões de administrador.'
    end
  end

  def has_permission?(permission)
    return true if admin?
    current_user&.has_permission?(permission) || false
  end

  def require_permission(permission)
    unless has_permission?(permission)
      redirect_to root_path, alert: 'Você não tem permissão para acessar esta página.'
    end
  end

  private

  def set_csrf_cookie
    cookies["XSRF-TOKEN"] = form_authenticity_token
  end
end
