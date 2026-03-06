class VehiclesController < ApplicationController
  before_action :set_vehicle, only: [:show, :edit, :update, :destroy]

  def index
    @vehicles = Vehicle.where(soft_delete: false).includes(:client)
    case params[:sort]
    when 'alfabetica'
      @vehicles = @vehicles.order(:plate)
    when 'antigo'
      @vehicles = @vehicles.order(created_at: :asc)
    else
      @vehicles = @vehicles.order(created_at: :desc)
    end
  end

  def show
  end

  def new
    @vehicle = Vehicle.new
    @clients = Client.where(soft_delete: false).order(:name)
  end

  def create
    @vehicle = Vehicle.new(vehicle_params)
    if @vehicle.save
      redirect_to vehicles_path, notice: 'Veículo criado com sucesso!'
    else
      @clients = Client.where(soft_delete: false).order(:name)
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @clients = Client.where(soft_delete: false).order(:name)
  end

  def update
    if @vehicle.update(vehicle_params)
      redirect_to vehicles_path, notice: 'Veículo atualizado com sucesso!'
    else
      @clients = Client.where(soft_delete: false).order(:name)
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @vehicle.update(soft_delete: true)
    redirect_to vehicles_path, notice: 'Veículo excluído com sucesso!'
  end

  private

  def set_vehicle
    @vehicle = Vehicle.where(soft_delete: false).find(params[:id])
  end

  def vehicle_params
    params.require(:vehicle).permit(:client_id, :brand, :model, :year, :plate, :color, :chassis, :mileage)
  end
end
