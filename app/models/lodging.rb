class Lodging < ApplicationRecord
  has_one_attached :image

  enum :lodging_type, { ryokan: :ryokan, minshuku: :minshuku, hotel: :hotel }, validate: true

  IMAGE_TYPES = %w[image/jpeg image/png image/webp].freeze

  scope :matching, ->(keyword) {
    if keyword.present?
      pattern = "%#{sanitize_sql_like(keyword)}%"
      where("name ILIKE :pattern OR prefecture ILIKE :pattern", pattern: pattern)
    end
  }

  validates :name, :prefecture, :address, :phone_number, :description, presence: true
  validate :image_format, if: -> { image.attached? }

  private
    def image_format
      errors.add(:image, :unsupported_format) unless image.content_type.in?(IMAGE_TYPES)
    end
end
