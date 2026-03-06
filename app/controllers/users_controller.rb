class UsersController < ApplicationController
  before_action :set_user, only: [:show, :edit, :update, :destroy]
  before_action :require_admin, except: [:show]

  def index
    @users = User.where(soft_delete: false)
    case params[:sort]
    when 'alfabetica'
      @users = @users.order(:name)
    when 'antigo'
      @users = @users.order(created_at: :asc)
    else
      @users = @users.order(created_at: :desc)
    end
  end

  def show
  end

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params.except(:permissions))
    
    # Processar permissões - filtrar strings vazias e garantir que seja array
    permissions = params[:user][:permissions] || []
    permissions = permissions.reject(&:blank?) if permissions.is_a?(Array)
    @user.permissions = permissions
    
    if @user.save
      redirect_to users_path, notice: 'Usuário criado com sucesso!'
    else
      render :new, status: :unprocessable_entity
    end
  rescue => e
    Rails.logger.error "Erro ao criar usuário: #{e.message}"
    Rails.logger.error e.backtrace.join("\n")
    @user ||= User.new
    @user.errors.add(:base, "Erro ao criar usuário: #{e.message}")
    render :new, status: :unprocessable_entity
  end

  def edit
  end

  def update
    user_params_hash = user_params.to_h
    
    # Não atualizar password se estiver vazio
    if user_params_hash[:password].blank?
      user_params_hash.delete(:password)
      user_params_hash.delete(:password_confirmation)
    end
    
    # Processar permissões - filtrar strings vazias e garantir que seja array
    permissions = params[:user][:permissions] || []
    permissions = permissions.reject(&:blank?) if permissions.is_a?(Array)
    user_params_hash[:permissions] = permissions
    
    if @user.update(user_params_hash)
      redirect_to users_path, notice: 'Usuário atualizado com sucesso!'
    else
      render :edit, status: :unprocessable_entity
    end
  rescue => e
    Rails.logger.error "Erro ao atualizar usuário: #{e.message}"
    Rails.logger.error e.backtrace.join("\n")
    @user.errors.add(:base, "Erro ao atualizar usuário: #{e.message}")
    render :edit, status: :unprocessable_entity
  end

  def destroy
    @user.update(soft_delete: true)
    redirect_to users_path, notice: 'Usuário excluído com sucesso!'
  end

  def finished_orders
    @service_orders = ServiceOrder.where(soft_delete: false, execution_status: 'Finalizado').order(id: :desc)
  end

  private

  def set_user
    @user = User.where(soft_delete: false).find(params[:id])
  end

  def user_params
    permitted = params.require(:user).permit(:username, :name, :cpf, :role, :password, :password_confirmation, :is_admin, :email)
    # Remover password se estiver vazio na edição
    if params[:action] == 'update' && permitted[:password].blank?
      permitted.delete(:password)
      permitted.delete(:password_confirmation)
    end
    permitted
  end
end
