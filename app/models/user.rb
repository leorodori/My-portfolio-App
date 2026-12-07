class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :categories, dependent: :destroy

  attr_accessor :email_confirmation

  validates :email_confirmation,
            presence: true,
            if: :email_confirmation_required?
  validates :email,
            confirmation: { message: "と確認用メールアドレスが一致しません" },
            if: :email_confirmation_required?

  private

  def email_confirmation_required?
    (persisted? && will_save_change_to_email?) || email_confirmation.present?
  end
end