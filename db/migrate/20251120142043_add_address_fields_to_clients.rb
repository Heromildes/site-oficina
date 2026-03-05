class AddAddressFieldsToClients < ActiveRecord::Migration[8.1]
  def change
    add_column :clients, :street, :string
    add_column :clients, :number, :string
    add_column :clients, :neighborhood, :string
    add_column :clients, :city, :string
  end
end
