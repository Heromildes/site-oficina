class AccountsReceivablesController < ApplicationController
  before_action :set_accounts_receivable, only: [:show, :edit, :update, :destroy, :confirm_receipt]

  def index
    if params[:clear] == 'true'
      cookies.delete(:accounts_receivable_start_date)
      cookies.delete(:accounts_receivable_end_date)
      redirect_to accounts_receivables_path and return
    end

    @accounts_receivables = AccountsReceivable.where(soft_delete: false)

    start_date = params[:startDate].presence || cookies[:accounts_receivable_start_date]
    end_date = params[:endDate].presence || cookies[:accounts_receivable_end_date]

    if params[:startDate].present? && params[:endDate].present?
      cookies[:accounts_receivable_start_date] = { value: params[:startDate], expires: 1.year.from_now }
      cookies[:accounts_receivable_end_date] = { value: params[:endDate], expires: 1.year.from_now }
    end

    if start_date.present? && end_date.present?
      @accounts_receivables = @accounts_receivables.where(created_at: Date.parse(start_date).beginning_of_day..Date.parse(end_date).end_of_day)
      @filtering_by_date = true
      @filter_start_date = start_date
      @filter_end_date = end_date
    else
      start_of_month = Date.current.beginning_of_month
      end_of_month = Date.current.end_of_month
      @accounts_receivables = @accounts_receivables.where(created_at: start_of_month.beginning_of_day..end_of_month.end_of_day)
      @filter_start_date = start_of_month
      @filter_end_date = end_of_month
    end

    if params[:category].present?
      @accounts_receivables = @accounts_receivables.where(category: params[:category])
    end

    case params[:sort]
    when 'alfabetica'
      @accounts_receivables = @accounts_receivables.order(:description)
    when 'antigo'
      @accounts_receivables = @accounts_receivables.order(created_at: :asc)
    else
      @accounts_receivables = @accounts_receivables.order(created_at: :desc)
    end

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
    @accounts_receivables = filter_receivables
    load_service_orders
    render :index
  end

  def create
    @accounts_receivable = AccountsReceivable.new(accounts_receivable_params)
    @accounts_receivable.user_id = current_user.id
    @accounts_receivable.user_name = current_user.name
    if @accounts_receivable.save
      redirect_to accounts_receivables_path(month_range_query_for(@accounts_receivable)), notice: 'Conta a receber criada com sucesso!'
    else
      @accounts_receivables = filter_receivables
      load_service_orders
      render :index, status: :unprocessable_entity
    end
  end

  def edit
    @accounts_receivables = filter_receivables
    existing_order_ids = AccountsReceivable.where(soft_delete: false).where.not(service_order_id: nil).where.not(id: @accounts_receivable.id).pluck(:service_order_id)
    @service_orders = ServiceOrder.where(soft_delete: false, execution_status: 'Finalizado')
                                  .where.not(id: existing_order_ids)
                                  .includes(:client)
                                  .order(id: :desc)
    render :index
  end

  def update
    if @accounts_receivable.update(accounts_receivable_params)
      redirect_to accounts_receivables_path(month_range_query_for(@accounts_receivable)), notice: 'Conta a receber atualizada com sucesso!'
    else
      @accounts_receivables = filter_receivables
      load_service_orders
      render :index, status: :unprocessable_entity
    end
  end

  def destroy
    query = month_range_query_for(@accounts_receivable)
    @accounts_receivable.update(soft_delete: true)
    redirect_to accounts_receivables_path(query), notice: 'Conta a receber excluída com sucesso!'
  end

  def confirm_receipt
    receipt_date = params[:receipt_date].present? ? Date.parse(params[:receipt_date]) : Date.current
    @accounts_receivable.update(
      is_received: true,
      receipt_date: receipt_date,
      payment_method: params[:payment_method]
    )
    redirect_to accounts_receivables_path(month_range_query_for(@accounts_receivable)), notice: 'Recebimento confirmado com sucesso!'
  end

  def report
    @company = Company.first
    @accounts_receivables = AccountsReceivable.where(soft_delete: false)

    if params[:startDate].present? && params[:endDate].present?
      @accounts_receivables = @accounts_receivables.where(created_at: Date.parse(params[:startDate]).beginning_of_day..Date.parse(params[:endDate]).end_of_day)
    end

    @accounts_receivables = @accounts_receivables.order(created_at: :desc)
    render layout: false
  end

  private

  def set_accounts_receivable
    @accounts_receivable = AccountsReceivable.where(soft_delete: false).find(params[:id])
  end

  def accounts_receivable_params
    params.require(:accounts_receivable).permit(:service_order_id, :description, :value, :is_received, :receipt_date, :observations, :category, :payment_method)
  end

  def filter_receivables
    receivables = AccountsReceivable.where(soft_delete: false)
    start_of_month = Date.current.beginning_of_month
    end_of_month = Date.current.end_of_month
    receivables.where(created_at: start_of_month.beginning_of_day..end_of_month.end_of_day).order(created_at: :desc)
  end

  def load_service_orders
    existing_order_ids = AccountsReceivable.where(soft_delete: false).where.not(service_order_id: nil).pluck(:service_order_id)
    @service_orders = ServiceOrder.where(soft_delete: false, execution_status: 'Finalizado')
                                  .where.not(id: existing_order_ids)
                                  .includes(:client)
                                  .order(id: :desc)
  end

  def month_range_query_for(record)
    anchor = record.created_at.to_date
    {
      startDate: anchor.beginning_of_month.to_s,
      endDate: anchor.end_of_month.to_s
    }
  end
end
