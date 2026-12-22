module HasImage
  extend ActiveSupport::Concern

  IMAGE_TYPES = %w[image/jpeg image/png image/webp].freeze

  included do
    has_one_attached :image
    validate :image_format, if: -> { image.attached? }
  end

  private
    def image_format
      errors.add(:image, :unsupported_format) unless image.content_type.in?(IMAGE_TYPES)
    end
end
