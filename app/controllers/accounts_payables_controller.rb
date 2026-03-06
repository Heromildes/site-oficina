class AccountsPayablesController < ApplicationController
  before_action :set_accounts_payable, only: [:show, :edit, :update, :destroy, :confirm_payment]

  def index
    if params[:clear] == 'true'
      cookies.delete(:accounts_payable_start_date)
      cookies.delete(:accounts_payable_end_date)
      redirect_to accounts_payables_path and return
    end

    @accounts_payables = AccountsPayable.where(soft_delete: false)

    start_date = params[:startDate].presence || cookies[:accounts_payable_start_date]
    end_date = params[:endDate].presence || cookies[:accounts_payable_end_date]

    if params[:startDate].present? && params[:endDate].present?
      cookies[:accounts_payable_start_date] = { value: params[:startDate], expires: 1.year.from_now }
      cookies[:accounts_payable_end_date] = { value: params[:endDate], expires: 1.year.from_now }
    end

    if start_date.present? && end_date.present?
      @accounts_payables = @accounts_payables.where(due_date: start_date..end_date)
      @filtering_by_date = true
      @filter_start_date = start_date
      @filter_end_date = end_date
    else
      start_of_month = Date.current.beginning_of_month
      end_of_month = Date.current.end_of_month
      @accounts_payables = @accounts_payables.where(due_date: start_of_month..end_of_month)
      @filter_start_date = start_of_month
      @filter_end_date = end_of_month
    end

    if params[:category].present?
      @accounts_payables = @accounts_payables.where(category: params[:category])
    end

    case params[:sort]
    when 'alfabetica'
      @accounts_payables = @accounts_payables.order(:description)
    when 'antigo'
      @accounts_payables = @accounts_payables.order(due_date: :asc)
    else
      @accounts_payables = @accounts_payables.order(due_date: :desc)
    end
  end

  def show
  end

  def new
    @accounts_payable = AccountsPayable.new
    @accounts_payables = filter_payables
    render :index
  end

  def create
    @accounts_payable = AccountsPayable.new(accounts_payable_params)
    @accounts_payable.user_id = current_user.id
    @accounts_payable.user_name = current_user.name
    if @accounts_payable.save
      redirect_to accounts_payables_path, notice: 'Conta a pagar criada com sucesso!'
    else
      @accounts_payables = filter_payables
      render :index, status: :unprocessable_entity
    end
  end

  def edit
    @accounts_payables = filter_payables
    render :index
  end

  def update
    if @accounts_payable.update(accounts_payable_params)
      redirect_to accounts_payables_path, notice: 'Conta a pagar atualizada com sucesso!'
    else
      @accounts_payables = filter_payables
      render :index, status: :unprocessable_entity
    end
  end

  def destroy
    @accounts_payable.update(soft_delete: true)
    redirect_to accounts_payables_path, notice: 'Conta a pagar excluída com sucesso!'
  end

  def confirm_payment
    @accounts_payable.update(is_paid: true, payment_date: Date.current)
    redirect_to accounts_payables_path, notice: 'Pagamento confirmado com sucesso!'
  end

  def report
    @company = Company.first
    @accounts_payables = AccountsPayable.where(soft_delete: false)

    if params[:startDate].present? && params[:endDate].present?
      @accounts_payables = @accounts_payables.where(due_date: params[:startDate]..params[:endDate])
    end

    @accounts_payables = @accounts_payables.order(due_date: :asc)
    render layout: false
  end

  private

  def set_accounts_payable
    @accounts_payable = AccountsPayable.where(soft_delete: false).find(params[:id])
  end

  def accounts_payable_params
    params.require(:accounts_payable).permit(:description, :value, :due_date, :is_paid, :payment_date, :observations, :category, :payment_method, :bank)
  end

  def filter_payables
    payables = AccountsPayable.where(soft_delete: false)
    start_of_month = Date.current.beginning_of_month
    end_of_month = Date.current.end_of_month
    payables.where(due_date: start_of_month..end_of_month).order(due_date: :asc)
  end
end
