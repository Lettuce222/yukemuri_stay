require "rails_helper"

RSpec.describe RoomInventory, type: :model do
  it "満室の日は残り0室で登録できる" do
    expect(build(:room_inventory, remaining_rooms: 0)).to be_valid
  end

  it "残り室数が負の場合は登録できない" do
    inventory = build(:room_inventory, remaining_rooms: -1)

    expect(inventory).to be_invalid
    expect(inventory.errors[:remaining_rooms]).to be_present
  end

  it "同じ部屋タイプに同じ宿泊日の在庫を重複して登録できない" do
    inventory = create(:room_inventory)
    duplicate = inventory.dup

    expect(duplicate).to be_invalid
    expect(duplicate.errors[:stay_date]).to be_present
  end

  it "部屋タイプか宿泊日が異なれば別の在庫として登録できる" do
    inventory = create(:room_inventory)

    other_room = build(:room_inventory, room_type: create(:room_type), stay_date: inventory.stay_date)
    next_day = build(:room_inventory, room_type: inventory.room_type, stay_date: inventory.stay_date.next_day)

    expect(other_room).to be_valid
    expect(next_day).to be_valid
  end
end
