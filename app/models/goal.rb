class Goal < ApplicationRecord
  belongs_to :category, counter_cache: true
  belongs_to :unit

  scope :for_user, ->(user) { joins(:category).where(categories: { user_id: user.id }) }

  if Object.const_defined?(:Record) || File.exist?(Rails.root.join("app/models/record.rb"))
    has_many :records, dependent: :destroy
  end

  validates :name, presence: true
  validates :target_value, presence: true, numericality: { greater_than: 0 }
  validates :deadline, presence: true
  validate :unit_belongs_to_category
  validate :unit_unchangeable_when_records_exist

  def total_value
    return 0.to_d unless self.class.reflect_on_association(:records)

    if records.loaded?
      records.sum { |record| record.value.to_d }
    else
      records.sum(:value).to_d
    end
  end

  def raw_achievement_rate(achieved_value = total_value)
    return 0.to_d if target_value.blank? || target_value.to_d <= 0

    (achieved_value.to_d / target_value.to_d) * 100
  end

  def achievement_rate(achieved_value = total_value)
    raw_achievement_rate(achieved_value).round(1)
  end

  def remaining_value(achieved_value = total_value)
    return 0.to_d if target_value.blank?

    remaining = target_value.to_d - achieved_value.to_d
    remaining.positive? ? remaining : 0.to_d
  end

  def remaining_days(as_of: Date.current)
    return nil if deadline.blank?

    (deadline - as_of).to_i + 1
  end

  def required_pace(achieved_value = total_value, as_of: Date.current)
    remaining = remaining_value(achieved_value)
    return nil if remaining <= 0

    days = remaining_days(as_of: as_of)
    return nil if days.nil? || days <= 0

    (remaining.to_d / days.to_d).ceil(2)
  end

  private

  def unit_belongs_to_category
    return if category.blank? || unit.blank?

    unless unit.category_id == category_id
      errors.add(:unit_id, "は選択したカテゴリに紐づく単位を選択してください")
    end
  end

  def unit_unchangeable_when_records_exist
    return if new_record? || !will_save_change_to_unit_id?
    return unless self.class.reflect_on_association(:records) && records.exists?

    errors.add(:unit_id, "は実績が登録されているため変更できません")
  end
end