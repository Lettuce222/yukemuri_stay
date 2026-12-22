require "rails_helper"

RSpec.describe RoomInventory, type: :model do
  it "満室の日は残り0室で登録できる" do
    expect(build(:room_inventory, remaining_rooms: 0)).to be_valid
  end
end
