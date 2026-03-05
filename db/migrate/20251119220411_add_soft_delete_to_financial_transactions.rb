class AddSoftDeleteToFinancialTransactions < ActiveRecord::Migration[8.1]
  def change
    add_column :financial_transactions, :soft_delete, :boolean, default: false, null: false
  end
end
