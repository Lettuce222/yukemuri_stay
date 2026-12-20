class Lodging < ApplicationRecord
  has_one_attached :image

  validates :name, :prefecture, :address, :phone_number, :lodging_type, :description, presence: true
end
