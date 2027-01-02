require "rails_helper"

RSpec.describe RoomType, type: :model do
  it "キャンセル済みの予約だけでも部屋タイプを削除できず、在庫と予約が残る" do
    reservation = create(:reservation, status: :cancelled)
    room_type = reservation.room_type
    inventory = create(:room_inventory, room_type:)

    expect(room_type.destroy).to be(false)
    expect(room_type.errors[:base]).to be_present
    expect(room_type.reload.room_inventories).to contain_exactly(inventory)
    expect(room_type.reservations).to contain_exactly(reservation)
  end

  it "子ども1人1泊の税抜料金は基本料金の70%の1円未満を切り捨てる" do
    room_type = build(:room_type, base_price: 12_005)

    expect(room_type.child_price).to eq(8_403)
  end

  it "定員1人、基本料金1円、表示順1で登録できる" do
    room_type = build(:room_type, capacity: 1, base_price: 1, display_order: 1)

    expect(room_type).to be_valid
  end

  it "大人1人1泊の税込料金は消費税10%の1円未満を切り捨てる" do
    room_type = build(:room_type, base_price: 12_009)

    expect(room_type.base_price_with_tax).to eq(13_209)
  end

  it "部屋タイプを削除すると、同じ宿の別の部屋タイプの在庫は残る" do
    room_type = create(:room_type)
    other = create(:room_type, lodging: room_type.lodging)
    create(:room_inventory, room_type:)
    remaining = create(:room_inventory, room_type: other)

    room_type.destroy!

    expect(RoomInventory.all).to contain_exactly(remaining)
  end

  %i[capacity base_price display_order].each do |attribute|
    it "#{attribute} が0の場合は登録できない" do
      room_type = build(:room_type, attribute => 0)

      expect(room_type).to be_invalid
      expect(room_type.errors[attribute]).to be_present
    end
  end
end
