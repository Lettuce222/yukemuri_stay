class RoomInventory < ApplicationRecord
  belongs_to :room_type

  validates :stay_date, presence: true, uniqueness: { scope: :room_type_id }
  validates :remaining_rooms, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
