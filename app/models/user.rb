class User < ApplicationRecord
  include PasswordAuthentication

  has_many :reservations, dependent: :nullify

  validates :name, presence: true

  # Deviseは確認用パスワードがnilだと一致を検証しないため、新規登録時は入力を必須にする。
  validates :password_confirmation, presence: true, on: :create

  # dependent: :nullify で予約者を外す前に確認する。
  before_destroy :ensure_no_reserved_reservations, prepend: true

  private
    def ensure_no_reserved_reservations
      return unless reservations.reserved.exists?

      errors.add(:base, "予約済みの宿泊があるため退会できません")
      throw :abort
    end
end
