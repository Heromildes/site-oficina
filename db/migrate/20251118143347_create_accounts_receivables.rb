class CreateAccountsReceivables < ActiveRecord::Migration[8.1]
  def change
    create_table :accounts_receivables do |t|
      t.text :description, null: false
      t.decimal :value, precision: 10, scale: 2, null: false
      t.string :category
      t.text :observations
      t.references :service_order, null: true, foreign_key: true
      t.boolean :is_received, default: false
      t.string :payment_method
      t.date :receipt_date
      t.references :user, null: true, foreign_key: true
      t.string :user_name

      t.timestamps
    end
  end
end
