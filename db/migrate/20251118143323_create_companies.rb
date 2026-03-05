class CreateCompanies < ActiveRecord::Migration[8.1]
  def change
    create_table :companies do |t|
      t.string :fantasy_name, null: false
      t.string :cnpj
      t.text :address
      t.string :phone
      
      t.index :cnpj, unique: true

      t.timestamps
    end
  end
end
