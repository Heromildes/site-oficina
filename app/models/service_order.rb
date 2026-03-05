class ServiceOrder < ApplicationRecord
  include Uppercaseable

  belongs_to :vehicle, optional: true
  belongs_to :client, optional: true
  has_many :service_order_parts, dependent: :destroy

  validates :execution_status, presence: true
  validates :total_value, presence: true, numericality: { greater_than_or_equal_to: 0 }
end
