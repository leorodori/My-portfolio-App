class Category < ApplicationRecord
  belongs_to :user
  has_many :units, dependent: :destroy
  has_many :goals, dependent: :restrict_with_error

  accepts_nested_attributes_for :units, allow_destroy: true, reject_if: :all_blank

  validates :name, presence: true

  def unit_totals
    records_by_unit_id = Hash.new { |hash, key| hash[key] = 0.to_d }

    Record.joins(:goal)
          .where(goals: { category_id: id })
          .pluck("goals.unit_id", :value)
          .each do |unit_id, value|
            records_by_unit_id[unit_id] += value.to_d
          end

    units.order(:id).map do |unit|
      {
        unit: unit,
        total: records_by_unit_id[unit.id]
      }
    end
  end
end