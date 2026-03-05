class AddSoftDeleteToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :soft_delete, :boolean, default: false, null: false
  end
end
