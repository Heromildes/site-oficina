class AddSoftDeleteToAccountsReceivables < ActiveRecord::Migration[8.1]
  def change
    add_column :accounts_receivables, :soft_delete, :boolean, default: false, null: false
  end
end
