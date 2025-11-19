class AccountsReceivablesController < ApplicationController
  before_action :set_accounts_receivable, only: [:show, :edit, :update, :destroy]

  def index
    @accounts_receivables = AccountsReceivable.where(soft_delete: false).order(created_at: :desc)
  end

  def show
  end

  def new
    @accounts_receivable = AccountsReceivable.new
    @service_orders = ServiceOrder.where(soft_delete: false).order(id: :desc)
  end

  def create
    @accounts_receivable = AccountsReceivable.new(accounts_receivable_params)
    @accounts_receivable.user_id = current_user.id
    if @accounts_receivable.save
      redirect_to accounts_receivables_path, notice: 'Conta a receber criada com sucesso!'
    else
      @service_orders = ServiceOrder.where(soft_delete: false).order(id: :desc)
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @service_orders = ServiceOrder.order(id: :desc)
  end

  def update
    if @accounts_receivable.update(accounts_receivable_params)
      redirect_to accounts_receivables_path, notice: 'Conta a receber atualizada com sucesso!'
    else
      @service_orders = ServiceOrder.where(soft_delete: false).order(id: :desc)
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @accounts_receivable.update(soft_delete: true)
    redirect_to accounts_receivables_path, notice: 'Conta a receber excluída com sucesso!'
  end

  private

  def set_accounts_receivable
    @accounts_receivable = AccountsReceivable.where(soft_delete: false).find(params[:id])
  end

  def accounts_receivable_params
    params.require(:accounts_receivable).permit(:service_order_id, :description, :value, :is_received, :received_date, :observations)
  end
end
