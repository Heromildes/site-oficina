class FinancialTransactionsController < ApplicationController
  before_action :set_financial_transaction, only: [:show, :edit, :update, :destroy]
  before_action -> { require_permission('financial') }, only: [:index, :show, :new, :create, :edit, :update, :destroy, :pdf]

  def index
    # Consolidar dados de FinancialTransaction, AccountsPayable e AccountsReceivable
    consolidated = []
    
    # Adicionar FinancialTransactions
    financial_transactions = FinancialTransaction.where(soft_delete: false)
    if params[:startDate].present? || params[:endDate].present?
      financial_transactions = financial_transactions.where('date >= ?', params[:startDate]) if params[:startDate].present?
      financial_transactions = financial_transactions.where('date <= ?', params[:endDate]) if params[:endDate].present?
    end
    financial_transactions.order(date: :desc).each do |ft|
      consolidated << {
        id: "transaction-#{ft.id}",
        type: ft.type,
        description: ft.description,
        category: ft.category,
        value: ft.value,
        date: ft.date || ft.created_at,
        payment_method: ft.payment_method,
        observations: ft.observations,
        user_name: ft.user_name,
        source: 'Lançamento Manual',
        transaction: ft
      }
    end
    
    # Adicionar AccountsPayable
    accounts_payables = AccountsPayable.where(soft_delete: false)
    if params[:startDate].present? || params[:endDate].present?
      accounts_payables = accounts_payables.where('payment_date >= ? OR due_date >= ?', params[:startDate], params[:startDate]) if params[:startDate].present?
      accounts_payables = accounts_payables.where('payment_date <= ? OR due_date <= ?', params[:endDate], params[:endDate]) if params[:endDate].present?
    end
    accounts_payables.order(created_at: :desc).each do |ap|
      date = ap.payment_date || ap.due_date || ap.created_at
      consolidated << {
        id: "payable-#{ap.id}",
        type: 'despesa',
        description: ap.description,
        category: ap.category,
        value: ap.value,
        date: date,
        payment_method: ap.payment_method,
        observations: ap.observations,
        user_name: ap.user_name,
        source: 'Conta a Pagar',
        status: ap.is_paid ? 'Paga' : 'Pendente',
        payable: ap
      }
    end
    
    # Adicionar AccountsReceivable
    accounts_receivables = AccountsReceivable.where(soft_delete: false)
    if params[:startDate].present? || params[:endDate].present?
      accounts_receivables = accounts_receivables.where('receipt_date >= ? OR created_at >= ?', params[:startDate], params[:startDate]) if params[:startDate].present?
      accounts_receivables = accounts_receivables.where('receipt_date <= ? OR created_at <= ?', params[:endDate], params[:endDate]) if params[:endDate].present?
    end
    accounts_receivables.order(created_at: :desc).each do |ar|
      date = ar.receipt_date || ar.created_at
      consolidated << {
        id: "receivable-#{ar.id}",
        type: 'receita',
        description: ar.description,
        category: ar.category,
        value: ar.value,
        date: date,
        payment_method: ar.payment_method,
        observations: ar.observations,
        user_name: ar.user_name,
        source: ar.service_order_id ? 'OS Finalizada' : 'Receita Manual',
        status: ar.is_received ? 'Recebida' : 'Pendente',
        receivable: ar
      }
    end
    
    # Ordenar conforme params[:sort]
    case params[:sort]
    when 'alfabetica'
      @financial_transactions = consolidated.sort_by { |item| (item[:description] || '').to_s.upcase }
    when 'antigo'
      @financial_transactions = consolidated.sort_by { |item| item[:date].to_s }
    else
      @financial_transactions = consolidated.sort_by { |item| item[:date] }.reverse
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
