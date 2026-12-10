class Goal < ApplicationRecord
  belongs_to :category
  belongs_to :unit

  validates :name, presence: true
  validates :target_value, presence: true, numericality: { greater_than: 0 }
  validates :deadline, presence: true
  validate :unit_belongs_to_category

  private

  def unit_belongs_to_category
    return if category.blank? || unit.blank?

    unless unit.category_id == category_id
      errors.add(:unit_id, "は選択したカテゴリに紐づく単位を選択してください")
    end
  end
end