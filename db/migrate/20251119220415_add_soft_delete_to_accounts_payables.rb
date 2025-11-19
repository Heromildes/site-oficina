class AddSoftDeleteToAccountsPayables < ActiveRecord::Migration[8.1]
  def change
    add_column :accounts_payables, :soft_delete, :boolean, default: false, null: false
  end
end
