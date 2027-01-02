class RoomType < ApplicationRecord
  include HasImage
  include Taxable

  belongs_to :lodging
  has_many :reservations, dependent: :restrict_with_error
  has_many :room_inventories, dependent: :delete_all

  MAX_INTEGER = 2**31 - 1 # PostgreSQLのinteger型の上限

  validates :name, presence: true
  validates :capacity, :base_price, :display_order, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: MAX_INTEGER }
  validates :name, :display_order, uniqueness: { scope: :lodging_id }

  def base_price_with_tax
    price_with_tax(base_price)
  end

  def child_price
    base_price * 70 / 100
  end
end
