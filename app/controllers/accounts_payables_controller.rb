class AccountsPayablesController < ApplicationController
  before_action :set_accounts_payable, only: [:show, :edit, :update, :destroy]

  def index
    @accounts_payables = AccountsPayable.where(soft_delete: false).order(due_date: :asc)
  end

  def show
  end

  def new
    @accounts_payable = AccountsPayable.new
    @accounts_payables = AccountsPayable.where(soft_delete: false).order(due_date: :asc)
    render :index
  end

  def create
    @accounts_payable = AccountsPayable.new(accounts_payable_params)
    @accounts_payable.user_id = current_user.id
    @accounts_payable.user_name = current_user.name
    if @accounts_payable.save
      redirect_to accounts_payables_path, notice: 'Conta a pagar criada com sucesso!'
    else
      @accounts_payables = AccountsPayable.where(soft_delete: false).order(due_date: :asc)
      render :index, status: :unprocessable_entity
    end
  end

  def edit
    @accounts_payables = AccountsPayable.where(soft_delete: false).order(due_date: :asc)
    render :index
  end

  def update
    if @accounts_payable.update(accounts_payable_params)
      redirect_to accounts_payables_path, notice: 'Conta a pagar atualizada com sucesso!'
    else
      @accounts_payables = AccountsPayable.where(soft_delete: false).order(due_date: :asc)
      render :index, status: :unprocessable_entity
    end
  end

  def destroy
    @accounts_payable.update(soft_delete: true)
    redirect_to accounts_payables_path, notice: 'Conta a pagar excluída com sucesso!'
  end

  private

  def set_accounts_payable
    @accounts_payable = AccountsPayable.where(soft_delete: false).find(params[:id])
  end

  def accounts_payable_params
    params.require(:accounts_payable).permit(:description, :value, :due_date, :is_paid, :payment_date, :observations, :category, :payment_method, :bank)
  end
end
