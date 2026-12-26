class Unit < ApplicationRecord
  belongs_to :category
  has_many :goals, dependent: :restrict_with_error

  validates :name, presence: true
end
