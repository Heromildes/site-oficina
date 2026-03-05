class Vehicle < ApplicationRecord
  include Uppercaseable

  belongs_to :client
  has_many :service_orders, dependent: :nullify

  def full_info
    [brand, model, year].compact.reject(&:blank?).join(' ')
  end

  def full_display
    info = full_info.presence || 'Sem informações'
    client_name = client&.name || 'Sem cliente'
    "#{info} - #{plate} (#{client_name})"
  end
end
