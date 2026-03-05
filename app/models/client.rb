class Client < ApplicationRecord
  include Uppercaseable

  has_many :vehicles, dependent: :destroy
  has_many :service_orders, dependent: :nullify

  validates :name, presence: true

  def full_address
    return nil unless street.present?
    
    parts = [street]
    parts << number if number.present?
    address_line = parts.join(', ')
    
    parts2 = []
    parts2 << neighborhood if neighborhood.present?
    parts2 << city if city.present?
    
    if parts2.any?
      address_line += " - #{parts2.join(', ')}"
    end
    
    address_line.present? ? address_line : nil
  end
end
