class AccountsReceivable < ApplicationRecord
  include Uppercaseable

  belongs_to :service_order, optional: true
  belongs_to :user, optional: true

  validates :description, presence: true
  validates :value, presence: true, numericality: { greater_than: 0 }
end
