class Company < ApplicationRecord
  include Uppercaseable

  validates :fantasy_name, presence: true
end
