class Record < ApplicationRecord
  belongs_to :goal

  validates :recorded_on, presence: true
  validates :value, presence: true, numericality: { greater_than: 0 }
end
