class Lodging < ApplicationRecord
  has_many :room_types, dependent: :destroy
  has_one_attached :image

  enum :lodging_type, { ryokan: :ryokan, minshuku: :minshuku, hotel: :hotel }, validate: true

  IMAGE_TYPES = %w[image/jpeg image/png image/webp].freeze

  validates :name, :prefecture, :address, :phone_number, :description, presence: true
  validate :image_format, if: -> { image.attached? }

  def self.filtered_by(name: nil, prefecture: nil)
    lodgings = prefecture.present? ? where(prefecture:) : all
    return lodgings if name.blank?

    lodgings.where("name ILIKE ?", "%#{sanitize_sql_like(name)}%")
  end

  private
    def image_format
      errors.add(:image, :unsupported_format) unless image.content_type.in?(IMAGE_TYPES)
    end
end
