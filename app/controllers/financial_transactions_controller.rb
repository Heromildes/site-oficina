class FinancialTransactionsController < ApplicationController
  before_action :set_financial_transaction, only: [:show, :edit, :update, :destroy]
  before_action -> { require_permission('financial') }, only: [:index, :show, :new, :create, :edit, :update, :destroy, :pdf]

  def index
    @financial_transactions = FinancialTransaction.where(soft_delete: false).order(date: :desc)
    if params[:startDate].present? || params[:endDate].present?
      @financial_transactions = @financial_transactions.where('date >= ?', params[:startDate]) if params[:startDate].present?
      @financial_transactions = @financial_transactions.where('date <= ?', params[:endDate]) if params[:endDate].present?
    end
  end

  def show
  end

  def new
    @financial_transaction = FinancialTransaction.new
  end

  def create
    @financial_transaction = FinancialTransaction.new(financial_transaction_params)
    @financial_transaction.user_id = current_user.id
    @financial_transaction.user_name = current_user.name
    if @financial_transaction.save
      redirect_to financial_transactions_path, notice: 'Transação criada com sucesso!'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @financial_transaction.update(financial_transaction_params)
      redirect_to financial_transactions_path, notice: 'Transação atualizada com sucesso!'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @financial_transaction.update(soft_delete: true)
    redirect_to financial_transactions_path, notice: 'Transação excluída com sucesso!'
  end

  def pdf
    @financial_transactions = FinancialTransaction.where(soft_delete: false).order(date: :desc)
    if params[:startDate].present? || params[:endDate].present?
      @financial_transactions = @financial_transactions.where('date >= ?', params[:startDate]) if params[:startDate].present?
      @financial_transactions = @financial_transactions.where('date <= ?', params[:endDate]) if params[:endDate].present?
    end
    # Renderizar PDF ou JSON para geração de PDF no frontend
  end

  private

  def set_financial_transaction
    @financial_transaction = FinancialTransaction.where(soft_delete: false).find(params[:id])
  end

  def financial_transaction_params
    params.require(:financial_transaction).permit(:type, :description, :observations, :value, :date, :category, :payment_method, :installments, :installment_value, :installment_dates)
  end
end
