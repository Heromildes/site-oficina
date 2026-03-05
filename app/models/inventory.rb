class Inventory < ApplicationRecord
  include Uppercaseable

  has_many :service_order_parts, dependent: :nullify

  validates :description, presence: true
  validates :quantity, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :purchase_price, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :sale_price, presence: true, numericality: { greater_than_or_equal_to: 0 }
end
