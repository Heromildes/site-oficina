class CreateAccountsPayables < ActiveRecord::Migration[8.1]
  def change
    create_table :accounts_payables do |t|
      t.text :description, null: false
      t.decimal :value, precision: 10, scale: 2, null: false
      t.date :due_date, null: false
      t.string :category
      t.text :observations
      t.boolean :is_paid, default: false
      t.string :payment_method
      t.string :bank
      t.date :payment_date
      t.references :user, null: true, foreign_key: true
      t.string :user_name

      t.timestamps
    end
  end
end
