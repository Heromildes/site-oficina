class HomeController < ApplicationController
  def index
    @stats = {
      clients: Client.where(soft_delete: false).count,
      vehicles: Vehicle.where(soft_delete: false).count,
      orders: ServiceOrder.where(soft_delete: false).where.not(execution_status: 'Finalizado').count
    }
    @company = Company.first
  end
end
