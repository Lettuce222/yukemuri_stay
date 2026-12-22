class Lodging < ApplicationRecord
  include HasImage

  has_many :room_types, dependent: :destroy

  enum :lodging_type, { ryokan: :ryokan, minshuku: :minshuku, hotel: :hotel }, validate: true

  validates :name, :prefecture, :address, :phone_number, :description, presence: true

  def self.filtered_by(name: nil, prefecture: nil, status: nil)
    lodgings = all
    lodgings = lodgings.where(prefecture:) if prefecture.present?
    lodgings = lodgings.where("name ILIKE ?", "%#{sanitize_sql_like(name)}%") if name.present?
    lodgings = lodgings.where(visible: true) if status == "visible"
    lodgings = lodgings.where(visible: false) if status == "hidden"
    lodgings
  end
end
