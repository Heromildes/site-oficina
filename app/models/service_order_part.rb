class ServiceOrderPart < ApplicationRecord
  include Uppercaseable

  belongs_to :service_order
  belongs_to :inventory, optional: true

  validates :description, presence: true
  validates :quantity, presence: true, numericality: { greater_than: 0 }
  validates :unit_price, presence: true, numericality: { greater_than_or_equal_to: 0 }
end
