class AddSoftDeleteToVehicles < ActiveRecord::Migration[8.1]
  def change
    add_column :vehicles, :soft_delete, :boolean, default: false, null: false
  end
end
