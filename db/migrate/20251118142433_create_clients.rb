class CreateClients < ActiveRecord::Migration[8.1]
  def change
    create_table :clients do |t|
      t.string :name, null: false
      t.string :cpf_cnpj
      t.string :phone
      t.string :email
      t.text :address

      t.timestamps
    end
  end
end
