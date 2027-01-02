class User < ApplicationRecord
  include PasswordAuthentication

  has_many :reservations

  validates :name, presence: true

  # Deviseは確認用パスワードがnilだと一致を検証しないため、新規登録時は入力を必須にする。
  validates :password_confirmation, presence: true, on: :create
end
