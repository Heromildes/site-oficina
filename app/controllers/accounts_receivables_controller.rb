class AccountsReceivablesController < ApplicationController
  before_action :set_accounts_receivable, only: [:show, :edit, :update, :destroy]

  def index
    @accounts_receivables = AccountsReceivable.where(soft_delete: false).order(created_at: :desc)
    # Filtrar apenas OS que ainda não foram convertidas em conta a receber
    existing_order_ids = AccountsReceivable.where(soft_delete: false).where.not(service_order_id: nil).pluck(:service_order_id)
    @service_orders = ServiceOrder.where(soft_delete: false, execution_status: 'Finalizado')
                                  .where.not(id: existing_order_ids)
                                  .includes(:client)
                                  .order(id: :desc)
  end

  def show
  end

  def new
    @accounts_receivable = AccountsReceivable.new
    @accounts_receivables = AccountsReceivable.where(soft_delete: false).order(created_at: :desc)
    # Filtrar apenas OS que ainda não foram convertidas em conta a receber
    existing_order_ids = AccountsReceivable.where(soft_delete: false).where.not(service_order_id: nil).pluck(:service_order_id)
    @service_orders = ServiceOrder.where(soft_delete: false, execution_status: 'Finalizado')
                                  .where.not(id: existing_order_ids)
                                  .includes(:client)
                                  .order(id: :desc)
    render :index
  end

  def create
    @accounts_receivable = AccountsReceivable.new(accounts_receivable_params)
    @accounts_receivable.user_id = current_user.id
    @accounts_receivable.user_name = current_user.name
    if @accounts_receivable.save
      redirect_to accounts_receivables_path, notice: 'Conta a receber criada com sucesso!'
    else
      @accounts_receivables = AccountsReceivable.where(soft_delete: false).order(created_at: :desc)
      existing_order_ids = AccountsReceivable.where(soft_delete: false).where.not(service_order_id: nil).pluck(:service_order_id)
      @service_orders = ServiceOrder.where(soft_delete: false, execution_status: 'Finalizado')
                                    .where.not(id: existing_order_ids)
                                    .includes(:client)
                                    .order(id: :desc)
      render :index, status: :unprocessable_entity
    end
  end

  def edit
    @accounts_receivables = AccountsReceivable.where(soft_delete: false).order(created_at: :desc)
    # Filtrar apenas OS que ainda não foram convertidas em conta a receber (mas incluir a OS atual se houver)
    existing_order_ids = AccountsReceivable.where(soft_delete: false).where.not(service_order_id: nil).where.not(id: @accounts_receivable.id).pluck(:service_order_id)
    @service_orders = ServiceOrder.where(soft_delete: false, execution_status: 'Finalizado')
                                  .where.not(id: existing_order_ids)
                                  .includes(:client)
                                  .order(id: :desc)
    render :index
  end

  def update
    if @accounts_receivable.update(accounts_receivable_params)
      redirect_to accounts_receivables_path, notice: 'Conta a receber atualizada com sucesso!'
    else
      @accounts_receivables = AccountsReceivable.where(soft_delete: false).order(created_at: :desc)
      existing_order_ids = AccountsReceivable.where(soft_delete: false).where.not(service_order_id: nil).pluck(:service_order_id)
      @service_orders = ServiceOrder.where(soft_delete: false, execution_status: 'Finalizado')
                                    .where.not(id: existing_order_ids)
                                    .includes(:client)
                                    .order(id: :desc)
      render :index, status: :unprocessable_entity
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
    params.require(:accounts_receivable).permit(:service_order_id, :description, :value, :is_received, :receipt_date, :observations, :category, :payment_method)
  end
end
