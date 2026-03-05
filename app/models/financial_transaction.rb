class FinancialTransaction < ApplicationRecord
  include Uppercaseable

  self.inheritance_column = :_type_disabled
  
  belongs_to :user, optional: true

  validates :type, presence: true, inclusion: { in: %w[receita despesa] }
  validates :value, presence: true, numericality: { greater_than: 0 }
  validates :date, presence: true
end
