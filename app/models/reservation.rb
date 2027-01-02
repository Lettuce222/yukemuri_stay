class Reservation < ApplicationRecord
  include Taxable

  class InsufficientInventoryError < StandardError; end
  class MissingInventoryError < StandardError; end
  class InvalidStatusError < StandardError; end

  attr_readonly :room_type_id, :check_in_date, :night_count, :adult_count, :child_count, :total_price

  # 退会後も宿泊済み・キャンセル済みの予約を残せるようにする。
  belongs_to :user, optional: true
  belongs_to :room_type

  enum :status, { reserved: :reserved, completed: :completed, cancelled: :cancelled }, validate: true

  validates :check_in_date, presence: true
  validates :night_count, numericality: { only_integer: true, in: 1..5 }
  validates :adult_count, :child_count, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  # enumの更新メソッドや通常の更新で在庫の返却と状態遷移の判定を迂回させない。
  validate :prevent_direct_status_change, on: :update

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

  def reserve!
    raise InvalidStatusError unless new_record? && reserved?

    transaction(requires_new: true) do
      # 見積もり後の変更を反映し、確定まで料金・定員・受付状態を維持する。
      if room_type_id
        self.room_type = RoomType.joins(:lodging).eager_load(:lodging).lock("FOR SHARE").find(room_type_id)
      end
      validate!

      inventories = locked_inventories
      unless inventories.size == night_count && inventories.all? { |inventory| inventory.remaining_rooms.positive? }
        raise InsufficientInventoryError
      end

      self.total_price = calculate_total_price
      save!
      inventories.each do |inventory|
        inventory.update!(remaining_rooms: inventory.remaining_rooms - 1)
      end
    end
    self
  end

  def cancellable?(by_admin: false)
    persisted? && reserved? && (by_admin || check_in_date > Date.current)
  end

  def cancel!(by_admin: false)
    with_lock(requires_new: true) do
      next if cancelled?
      raise InvalidStatusError unless cancellable?(by_admin:)

      inventories = locked_inventories
      raise MissingInventoryError unless inventories.size == night_count

      transition_to!(:cancelled)
      inventories.each do |inventory|
        inventory.update!(remaining_rooms: inventory.remaining_rooms + 1)
      end
    end
    self
  end

  def completable?
    persisted? && reserved? && check_out_date <= Date.current
  end

  def complete!
    with_lock(requires_new: true) do
      raise InvalidStatusError unless completable?

      transition_to!(:completed)
    end
    self
  end

  private
    def prevent_direct_status_change
      errors.add(:status, "は直接変更できません") if will_save_change_to_status?
    end

    def transition_to!(next_status)
      self.status = next_status
      save!(context: :transition)
    end

    def locked_inventories
      room_type.room_inventories.where(stay_date: stay_dates).order(:stay_date).lock.to_a
    end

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
