class AccountsPayable < ApplicationRecord
  include Uppercaseable

  belongs_to :user, optional: true

  validates :description, presence: true
  validates :value, presence: true, numericality: { greater_than: 0 }
  validates :due_date, presence: true
end
