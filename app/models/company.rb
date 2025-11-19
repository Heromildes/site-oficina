class Company < ApplicationRecord
  validates :fantasy_name, presence: true
end
