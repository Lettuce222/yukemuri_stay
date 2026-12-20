class Lodging < ApplicationRecord
  has_many :room_types, dependent: :destroy
  has_one_attached :image

  validates :name, :prefecture, :address, :phone_number, :lodging_type, :description, presence: true
end
