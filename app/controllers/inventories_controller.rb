class InventoriesController < ApplicationController
  before_action :set_inventory, only: [:show, :edit, :update, :destroy]
  before_action -> { require_permission('inventory') }, only: [:index, :show, :new, :create, :edit, :update, :destroy, :curva_abc]

  def index
    @inventories = Inventory.where(soft_delete: false)
    case params[:sort]
    when 'alfabetica'
      @inventories = @inventories.order(:description)
    when 'antigo'
      @inventories = @inventories.order(created_at: :asc)
    else
      @inventories = @inventories.order(created_at: :desc)
    end
  end

  def json_list
    @inventories = Inventory.where(soft_delete: false).order(:description)
    render json: @inventories.map { |item| 
      {
        id: item.id,
        description: item.description,
        internalCode: item.internal_code,
        salePrice: item.sale_price.to_f,
        quantity: item.quantity.to_i
      }
    }
  end

  def show
  end

  def new
    @inventory = Inventory.new
  end

  def create
    @inventory = Inventory.new(inventory_params)
    if @inventory.save
      redirect_to inventories_path, notice: 'Item criado com sucesso!'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @inventory.update(inventory_params)
      redirect_to inventories_path, notice: 'Item atualizado com sucesso!'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @inventory.update(soft_delete: true)
    redirect_to inventories_path, notice: 'Item excluído com sucesso!'
  end

  def curva_abc
    @inventories = Inventory.where(soft_delete: false).order(:description)
    @company = Company.first
    
    # Processar dados para relatório
    @processed_items = @inventories.map do |item|
      purchase_price = item.purchase_price.to_f
      sale_price = item.sale_price.to_f
      profit_margin = purchase_price > 0 ? (((sale_price - purchase_price) / purchase_price) * 100).round(2) : 0
      profit_value = sale_price - purchase_price
      quantity = item.quantity.to_f
      total_value = purchase_price * quantity
      total_sale_value = sale_price * quantity
      
      {
        id: item.id,
        internal_code: item.internal_code || '',
        barcode: item.barcode || '',
        description: item.description || '',
        ncm: item.ncm || '',
        purchase_price: purchase_price,
        sale_price: sale_price,
        quantity: quantity,
        min_quantity: item.min_quantity.to_f,
        storage_location: item.storage_location || '',
        supplier: item.supplier || '',
        compatible_vehicles: item.compatible_vehicles || '',
        last_purchase_date: item.last_purchase_date,
        profit_margin: profit_margin,
        profit_value: profit_value,
        total_value: total_value,
        total_sale_value: total_sale_value,
        status: quantity <= item.min_quantity.to_f && item.min_quantity.to_f > 0 ? 'Baixo Estoque' : 'Normal'
      }
    end
    
    @summary = {
      total_items: @processed_items.length,
      total_quantity: @processed_items.sum { |item| item[:quantity] },
      total_purchase_value: @processed_items.sum { |item| item[:total_value] },
      total_sale_value: @processed_items.sum { |item| item[:total_sale_value] },
      total_profit: @processed_items.sum { |item| item[:profit_value] * item[:quantity] },
      low_stock_items: @processed_items.count { |item| item[:status] == 'Baixo Estoque' }
    }
  end

  private

  def set_inventory
    @inventory = Inventory.where(soft_delete: false).find(params[:id])
  end

  def inventory_params
    params.require(:inventory).permit(:internal_code, :barcode, :description, :ncm, :purchase_price, :sale_price, :quantity, :min_quantity, :storage_location, :supplier, :compatible_vehicles, :last_purchase_date)
  end
end
