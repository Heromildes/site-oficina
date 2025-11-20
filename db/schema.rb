# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2025_11_20_142043) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "accounts_payables", force: :cascade do |t|
    t.string "bank"
    t.string "category"
    t.datetime "created_at", null: false
    t.text "description", null: false
    t.date "due_date", null: false
    t.boolean "is_paid", default: false
    t.text "observations"
    t.date "payment_date"
    t.string "payment_method"
    t.boolean "soft_delete", default: false, null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.string "user_name"
    t.decimal "value", precision: 10, scale: 2, null: false
    t.index ["user_id"], name: "index_accounts_payables_on_user_id"
  end

  create_table "accounts_receivables", force: :cascade do |t|
    t.string "category"
    t.datetime "created_at", null: false
    t.text "description", null: false
    t.boolean "is_received", default: false
    t.text "observations"
    t.string "payment_method"
    t.date "receipt_date"
    t.bigint "service_order_id"
    t.boolean "soft_delete", default: false, null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.string "user_name"
    t.decimal "value", precision: 10, scale: 2, null: false
    t.index ["service_order_id"], name: "index_accounts_receivables_on_service_order_id"
    t.index ["user_id"], name: "index_accounts_receivables_on_user_id"
  end

  create_table "clients", force: :cascade do |t|
    t.text "address"
    t.string "city"
    t.string "cpf_cnpj"
    t.datetime "created_at", null: false
    t.string "email"
    t.string "name", null: false
    t.string "neighborhood"
    t.string "number"
    t.string "phone"
    t.boolean "soft_delete", default: false, null: false
    t.string "street"
    t.datetime "updated_at", null: false
  end

  create_table "companies", force: :cascade do |t|
    t.text "address"
    t.string "cnpj"
    t.datetime "created_at", null: false
    t.string "fantasy_name", null: false
    t.string "phone"
    t.datetime "updated_at", null: false
    t.index ["cnpj"], name: "index_companies_on_cnpj", unique: true
  end

  create_table "financial_transactions", force: :cascade do |t|
    t.string "category"
    t.datetime "created_at", null: false
    t.datetime "date", null: false
    t.text "description"
    t.json "installment_dates"
    t.decimal "installment_value", precision: 10, scale: 2
    t.integer "installments", default: 1
    t.text "observations"
    t.string "payment_method", default: "Dinheiro"
    t.boolean "soft_delete", default: false, null: false
    t.string "type", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.string "user_name"
    t.decimal "value", precision: 10, scale: 2, null: false
    t.index ["user_id"], name: "index_financial_transactions_on_user_id"
  end

  create_table "inventories", force: :cascade do |t|
    t.string "barcode"
    t.text "compatible_vehicles"
    t.datetime "created_at", null: false
    t.text "description", null: false
    t.string "internal_code"
    t.datetime "last_purchase_date"
    t.integer "min_quantity", default: 0
    t.string "ncm"
    t.decimal "purchase_price", precision: 10, scale: 2, default: "0.0"
    t.integer "quantity", default: 0
    t.decimal "sale_price", precision: 10, scale: 2, default: "0.0"
    t.boolean "soft_delete", default: false, null: false
    t.string "storage_location"
    t.string "supplier"
    t.datetime "updated_at", null: false
  end

  create_table "service_order_parts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "description", null: false
    t.bigint "inventory_id"
    t.integer "quantity", default: 1
    t.bigint "service_order_id", null: false
    t.decimal "total_price", precision: 10, scale: 2, default: "0.0"
    t.decimal "unit_price", precision: 10, scale: 2, default: "0.0"
    t.datetime "updated_at", null: false
    t.index ["inventory_id"], name: "index_service_order_parts_on_inventory_id"
    t.index ["service_order_id"], name: "index_service_order_parts_on_service_order_id"
  end

  create_table "service_orders", force: :cascade do |t|
    t.text "additional_observations"
    t.text "client_address"
    t.string "client_cpf_cnpj"
    t.bigint "client_id"
    t.string "client_name"
    t.string "client_phone"
    t.text "client_request"
    t.datetime "created_at", null: false
    t.datetime "delivery_date"
    t.datetime "entry_date"
    t.string "execution_status", default: "Em Andamento"
    t.string "operator_name"
    t.string "operator_username"
    t.string "payment_method"
    t.json "payment_methods"
    t.text "services"
    t.boolean "soft_delete", default: false, null: false
    t.decimal "total_value", precision: 10, scale: 2, default: "0.0"
    t.datetime "updated_at", null: false
    t.bigint "vehicle_id"
    t.text "vehicle_info"
    t.string "vehicle_mileage"
    t.string "vehicle_plate"
    t.index ["client_id"], name: "index_service_orders_on_client_id"
    t.index ["vehicle_id"], name: "index_service_orders_on_vehicle_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "cpf"
    t.datetime "created_at", null: false
    t.string "email", default: ""
    t.string "encrypted_password", default: "", null: false
    t.boolean "is_admin", default: false
    t.string "name", null: false
    t.json "permissions"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.string "role"
    t.boolean "soft_delete", default: false, null: false
    t.datetime "updated_at", null: false
    t.string "username", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["username"], name: "index_users_on_username", unique: true
  end

  create_table "vehicles", force: :cascade do |t|
    t.string "brand"
    t.string "chassis"
    t.bigint "client_id", null: false
    t.string "color"
    t.datetime "created_at", null: false
    t.integer "mileage"
    t.string "model"
    t.string "plate"
    t.boolean "soft_delete", default: false, null: false
    t.datetime "updated_at", null: false
    t.integer "year"
    t.index ["client_id"], name: "index_vehicles_on_client_id"
  end

  add_foreign_key "accounts_payables", "users"
  add_foreign_key "accounts_receivables", "service_orders"
  add_foreign_key "accounts_receivables", "users"
  add_foreign_key "financial_transactions", "users"
  add_foreign_key "service_order_parts", "inventories"
  add_foreign_key "service_order_parts", "service_orders"
  add_foreign_key "service_orders", "clients"
  add_foreign_key "service_orders", "vehicles"
  add_foreign_key "vehicles", "clients"
end
