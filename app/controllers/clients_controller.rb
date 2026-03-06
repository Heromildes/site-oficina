class ClientsController < ApplicationController
  before_action :set_client, only: [:show, :edit, :update, :destroy]

  def index
    @clients = Client.where(soft_delete: false)
    case params[:sort]
    when 'alfabetica'
      @clients = @clients.order(:name)
    when 'antigo'
      @clients = @clients.order(created_at: :asc)
    else
      @clients = @clients.order(created_at: :desc)
    end
  end

  def show
  end

  def new
    @client = Client.new
  end

  def create
    @client = Client.new(client_params)
    if @client.save
      redirect_to clients_path, notice: 'Cliente criado com sucesso!'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @client.update(client_params)
      redirect_to clients_path, notice: 'Cliente atualizado com sucesso!'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @client.update(soft_delete: true)
    redirect_to clients_path, notice: 'Cliente excluído com sucesso!'
  end

  private

  def set_client
    @client = Client.where(soft_delete: false).find(params[:id])
  end

  def client_params
    params.require(:client).permit(:name, :cpf_cnpj, :phone, :email, :street, :number, :neighborhood, :city)
  end
end
