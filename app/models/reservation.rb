class Reservation < ApplicationRecord
  include Taxable

  # 退会後も宿泊済み・キャンセル済みの予約を残せるようにする。
  belongs_to :user, optional: true
  belongs_to :room_type

  enum :status, { reserved: :reserved, completed: :completed, cancelled: :cancelled }, validate: true

  validates :check_in_date, presence: true
  validates :night_count, numericality: { only_integer: true, in: 1..5 }
  validates :adult_count, :child_count, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  with_options on: :create do
    validates :user, presence: true
    validates :check_in_date, comparison: {
      greater_than: -> { Date.current }, less_than_or_equal_to: -> { Date.current + 90 }
    }, allow_nil: true
    validate :validate_guest_count
    validate :validate_availability
  end

  def check_out_date
    check_in_date + night_count
  end

  def stay_dates
    check_in_date...check_out_date
  end

  def guest_count
    adult_count + child_count
  end

  def calculate_total_price
    nightly_price = room_type.base_price * adult_count + room_type.child_price * child_count
    price_with_tax(nightly_price * night_count)
  end

  private
    def validate_guest_count
      return if adult_count.nil? || child_count.nil?

      errors.add(:base, "宿泊人数は1人以上にしてください") if guest_count.zero?
      errors.add(:base, "宿泊人数が部屋の定員を超えています") if room_type && guest_count > room_type.capacity
    end

    def validate_availability
      return unless room_type
      return if room_type.reservable? && room_type.lodging.visible?

      errors.add(:base, "この部屋タイプは現在予約を受け付けていません")
    end
end
