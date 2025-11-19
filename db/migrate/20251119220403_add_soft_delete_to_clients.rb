class AddSoftDeleteToClients < ActiveRecord::Migration[8.1]
  def change
    add_column :clients, :soft_delete, :boolean, default: false, null: false
  end
end
