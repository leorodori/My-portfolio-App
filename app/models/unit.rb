class Unit < ApplicationRecord
  belongs_to :category

  validates :name, presence: true
end