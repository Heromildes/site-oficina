class Users::SessionsController < Devise::SessionsController
  layout 'devise'
  
  prepend_before_action :configure_sign_in_params, only: [:create]
  skip_before_action :require_no_authentication, only: [:new]
  
  def new
    if user_signed_in?
      redirect_to sistema_path and return
    end
    super
  end
  
  def create
    super do |resource|
      if resource.persisted?
        redirect_to sistema_path, notice: 'Login realizado com sucesso!'
        return
      end
    end
  end
  
  protected

  # Override to use username instead of email
  def configure_sign_in_params
    devise_parameter_sanitizer.permit(:sign_in, keys: [:username, :password, :remember_me])
  end
end

