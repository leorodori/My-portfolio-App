class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :categories, dependent: :destroy
  has_many :goals, through: :categories

  attr_accessor :email_confirmation

  validates :email_confirmation,
            presence: true,
            if: :email_confirmation_required?
  validates :email,
            confirmation: { message: "と確認用メールアドレスが一致しません" },
            if: :email_confirmation_required?

  def average_achievement_rate
    user_goals = goals.to_a
    return nil if user_goals.empty?

    total_rate = user_goals.sum { |goal| goal.achievement_rate.to_d }
    (total_rate / user_goals.size.to_d).round(1)
  end

  def total_achievement_rate
    user_goals = goals.to_a
    return nil if user_goals.empty?

    user_goals.sum { |goal| goal.raw_achievement_rate.to_d }.round(1)
  end

  private

  def email_confirmation_required?
    (persisted? && will_save_change_to_email?) || email_confirmation.present?
  end
end