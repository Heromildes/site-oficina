class ServiceOrdersController < ApplicationController
  before_action :set_service_order, only: [:show, :edit, :update, :destroy, :print]

  def index
    @service_orders = ServiceOrder.where(soft_delete: false).includes(:client)
    case params[:sort]
    when 'alfabetica'
      @service_orders = @service_orders.order(Arel.sql("COALESCE(client_name, '') ASC"))
    when 'antigo'
      @service_orders = @service_orders.order(id: :asc)
    else
      @service_orders = @service_orders.order(id: :desc)
    end
  end

  def show
    @company = Company.first
    @parts = @service_order.service_order_parts
    # Parse payment_methods se for JSON string
    if @service_order.payment_methods.is_a?(String)
      begin
        @payment_methods = JSON.parse(@service_order.payment_methods)
      rescue JSON::ParserError
        @payment_methods = []
      end
    else
      @payment_methods = @service_order.payment_methods || []
    end

    respond_to do |format|
      format.html
      format.json do
        render json: {
          id: @service_order.id,
          client_name: @service_order.client&.name,
          total_value: @service_order.total_value
        }
      end
    end
  end

  def new
    @service_order = ServiceOrder.new
    @clients = Client.where(soft_delete: false).order(:name)
    @vehicles = Vehicle.where(soft_delete: false).includes(:client).order('brand, model, plate')
  end

  def create
    @service_order = ServiceOrder.new(service_order_params.except(:parts, :payment_methods))
    
    # Processar formas de pagamento
    if params[:service_order][:payment_methods].present?
      payment_methods = JSON.parse(params[:service_order][:payment_methods]) rescue []
      @service_order.payment_methods = payment_methods if payment_methods.is_a?(Array)
    end
    
    # Processar dados do veículo/cliente se vehicle_id foi selecionado
    if params[:service_order][:vehicle_id].present?
      vehicle = Vehicle.where(soft_delete: false).find_by(id: params[:service_order][:vehicle_id])
      if vehicle
        @service_order.vehicle_info = vehicle.full_info
        @service_order.vehicle_plate = vehicle.plate
        @service_order.vehicle_mileage = vehicle.mileage.to_s
        @service_order.client_id = vehicle.client_id
        if vehicle.client
          @service_order.client_name = vehicle.client.name
          @service_order.client_cpf_cnpj = vehicle.client.cpf_cnpj
          @service_order.client_phone = vehicle.client.phone
          @service_order.client_address = vehicle.client.full_address
        end
      end
    end
    
    # Processar operador
    if current_user
      @service_order.operator_name = current_user.name
      @service_order.operator_username = current_user.username
    end
    
    if @service_order.save
      # Processar peças
      if params[:service_order][:parts].present?
        parts = JSON.parse(params[:service_order][:parts]) rescue []
        parts.each do |part_data|
          @service_order.service_order_parts.create!(
            description: part_data['description'],
            quantity: part_data['quantity'].to_i,
            unit_price: part_data['unit_price'].to_f,
            total_price: (part_data['quantity'].to_i * part_data['unit_price'].to_f),
            inventory_id: part_data['inventory_id'].present? ? part_data['inventory_id'].to_i : nil
          )
        end
      end
      
      redirect_to service_orders_path, notice: 'Ordem de serviço criada com sucesso!'
    else
      @clients = Client.where(soft_delete: false).order(:name)
      @vehicles = Vehicle.where(soft_delete: false).includes(:client).order('brand, model, plate')
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @clients = Client.where(soft_delete: false).order(:name)
    @vehicles = Vehicle.where(soft_delete: false).includes(:client).order('brand, model, plate')
    @existing_parts = @service_order.service_order_parts.map do |part|
      {
        description: part.description,
        quantity: part.quantity,
        unit_price: part.unit_price.to_f,
        inventory_id: part.inventory_id
      }
    end
    # Parse payment_methods se for JSON string
    payment_methods = @service_order.payment_methods
    if payment_methods.is_a?(String)
      begin
        payment_methods = JSON.parse(payment_methods)
      rescue JSON::ParserError
        payment_methods = []
      end
    end
    @existing_payment_methods = payment_methods || []
  end

  def update
    update_params = service_order_params.except(:parts, :payment_methods)
    
    # Processar formas de pagamento
    if params[:service_order][:payment_methods].present?
      payment_methods = JSON.parse(params[:service_order][:payment_methods]) rescue []
      update_params[:payment_methods] = payment_methods if payment_methods.is_a?(Array)
    end
    
    # Processar dados do veículo/cliente se vehicle_id foi selecionado
    if params[:service_order][:vehicle_id].present?
      vehicle = Vehicle.where(soft_delete: false).find_by(id: params[:service_order][:vehicle_id])
      if vehicle
        update_params[:vehicle_info] = vehicle.full_info
        update_params[:vehicle_plate] = vehicle.plate
        update_params[:vehicle_mileage] = vehicle.mileage.to_s
        update_params[:client_id] = vehicle.client_id
        if vehicle.client
          update_params[:client_name] = vehicle.client.name
          update_params[:client_cpf_cnpj] = vehicle.client.cpf_cnpj
          update_params[:client_phone] = vehicle.client.phone
          update_params[:client_address] = vehicle.client.full_address
        end
      end
    end
    
    if @service_order.update(update_params)
      # Remover peças antigas e adicionar novas
      @service_order.service_order_parts.destroy_all
      
      if params[:service_order][:parts].present?
        parts = JSON.parse(params[:service_order][:parts]) rescue []
        parts.each do |part_data|
          @service_order.service_order_parts.create!(
            description: part_data['description'],
            quantity: part_data['quantity'].to_i,
            unit_price: part_data['unit_price'].to_f,
            total_price: (part_data['quantity'].to_i * part_data['unit_price'].to_f),
            inventory_id: part_data['inventory_id'].present? ? part_data['inventory_id'].to_i : nil
          )
        end
      end
      
      redirect_to service_orders_path, notice: 'Ordem de serviço atualizada com sucesso!'
    else
      @clients = Client.where(soft_delete: false).order(:name)
      @vehicles = Vehicle.where(soft_delete: false).includes(:client).order('brand, model, plate')
      @existing_parts = @service_order.service_order_parts.map do |part|
        {
          description: part.description,
          quantity: part.quantity,
          unit_price: part.unit_price.to_f,
          inventory_id: part.inventory_id
        }
      end
      payment_methods = @service_order.payment_methods
      if payment_methods.is_a?(String)
        begin
          payment_methods = JSON.parse(payment_methods)
        rescue JSON::ParserError
          payment_methods = []
        end
      end
      @existing_payment_methods = payment_methods || []
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @service_order.update(soft_delete: true)
    redirect_to service_orders_path, notice: 'Ordem de serviço excluída com sucesso!'
  end

  def print
    # Renderizar página de impressão
  end

  private

  def set_service_order
    @service_order = ServiceOrder.where(soft_delete: false).find(params[:id])
  end

  def service_order_params
    params.require(:service_order).permit(:vehicle_id, :vehicle_info, :vehicle_plate, :vehicle_mileage, :client_id, :client_name, :client_cpf_cnpj, :client_phone, :client_address, :client_request, :services, :additional_observations, :delivery_date, :payment_method, :payment_methods, :execution_status, :total_value, :entry_date, :operator_name, :operator_username)
  end
end
