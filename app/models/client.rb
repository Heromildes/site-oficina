class Client < ApplicationRecord
  has_many :vehicles, dependent: :destroy
  has_many :service_orders, dependent: :nullify

  validates :name, presence: true
end
