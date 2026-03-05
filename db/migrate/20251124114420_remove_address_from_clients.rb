class RemoveAddressFromClients < ActiveRecord::Migration[8.1]
  def change
    remove_column :clients, :address, :text
  end
end
