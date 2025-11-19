class AddSoftDeleteToServiceOrders < ActiveRecord::Migration[8.1]
  def change
    add_column :service_orders, :soft_delete, :boolean, default: false, null: false
  end
end
