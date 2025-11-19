class AddSoftDeleteToInventories < ActiveRecord::Migration[8.1]
  def change
    add_column :inventories, :soft_delete, :boolean, default: false, null: false
  end
end
