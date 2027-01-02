class Reservation < ApplicationRecord
  # 退会後も宿泊済み・キャンセル済みの予約を残せるようにする。
  belongs_to :user, optional: true
  belongs_to :room_type

  enum :status, { reserved: :reserved, completed: :completed, cancelled: :cancelled }, validate: true

  validates :user, presence: true, on: :create
end
