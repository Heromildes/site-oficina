class CreateServiceOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :service_orders do |t|
      t.references :vehicle, null: true, foreign_key: true
      t.text :vehicle_info
      t.string :vehicle_plate
      t.string :vehicle_mileage
      t.references :client, null: true, foreign_key: true
      t.string :client_name
      t.string :client_cpf_cnpj
      t.string :client_phone
      t.text :client_address
      t.text :client_request
      t.text :services
      t.text :additional_observations
      t.datetime :delivery_date
      t.string :payment_method
      t.json :payment_methods
      t.string :execution_status, default: 'Em Andamento'
      t.decimal :total_value, precision: 10, scale: 2, default: 0
      t.datetime :entry_date
      t.string :operator_name
      t.string :operator_username

      t.timestamps
    end
  end
end
