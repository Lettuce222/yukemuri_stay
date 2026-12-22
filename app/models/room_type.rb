class RoomType < ApplicationRecord
  belongs_to :lodging
  has_many :room_inventories, dependent: :delete_all
  has_one_attached :image

  validates :name, presence: true
  validates :capacity, :base_price, :display_order, numericality: { only_integer: true, greater_than: 0 }
  validates :name, :display_order, uniqueness: { scope: :lodging_id }
end
