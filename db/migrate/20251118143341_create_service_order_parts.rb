class CreateServiceOrderParts < ActiveRecord::Migration[8.1]
  def change
    create_table :service_order_parts do |t|
      t.references :service_order, null: false, foreign_key: true
      t.references :inventory, null: true, foreign_key: true
      t.string :description, null: false
      t.integer :quantity, default: 1
      t.decimal :unit_price, precision: 10, scale: 2, default: 0
      t.decimal :total_price, precision: 10, scale: 2, default: 0

      t.timestamps
    end
  end
end
