class CreateInventories < ActiveRecord::Migration[8.1]
  def change
    create_table :inventories do |t|
      t.string :internal_code
      t.string :barcode
      t.text :description, null: false
      t.string :ncm
      t.decimal :purchase_price, precision: 10, scale: 2, default: 0
      t.decimal :sale_price, precision: 10, scale: 2, default: 0
      t.integer :quantity, default: 0
      t.integer :min_quantity, default: 0
      t.string :storage_location
      t.string :supplier
      t.text :compatible_vehicles
      t.datetime :last_purchase_date

      t.timestamps
    end
  end
end
