class Category < ApplicationRecord
  belongs_to :user
  has_many :units, dependent: :destroy

  accepts_nested_attributes_for :units, allow_destroy: true, reject_if: :all_blank

  validates :name, presence: true
end