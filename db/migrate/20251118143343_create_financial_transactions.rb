class CreateFinancialTransactions < ActiveRecord::Migration[8.1]
  def change
    create_table :financial_transactions do |t|
      t.string :type, null: false
      t.text :description
      t.text :observations
      t.decimal :value, precision: 10, scale: 2, null: false
      t.datetime :date, null: false
      t.string :category
      t.string :payment_method, default: 'Dinheiro'
      t.integer :installments, default: 1
      t.decimal :installment_value, precision: 10, scale: 2
      t.json :installment_dates
      t.references :user, null: true, foreign_key: true
      t.string :user_name

      t.timestamps
    end
  end
end
