class RoomType < ApplicationRecord
  belongs_to :lodging
  has_one_attached :image

  validates :name, presence: true, uniqueness: { scope: :lodging_id }
  validates :capacity, :base_price, numericality: { only_integer: true, greater_than: 0 }
  validates :display_order, numericality: { only_integer: true }, uniqueness: { scope: :lodging_id }
end
