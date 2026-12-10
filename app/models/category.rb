class Category < ApplicationRecord
  belongs_to :user
  has_many :units, dependent: :destroy
  has_many :goals, dependent: :restrict_with_error

  accepts_nested_attributes_for :units, allow_destroy: true, reject_if: :all_blank

  validates :name, presence: true
end