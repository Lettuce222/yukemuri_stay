require "rails_helper"

RSpec.describe RoomType, type: :model do
  it "定員1人、基本料金1円、表示順1で登録できる" do
    room_type = build(:room_type, capacity: 1, base_price: 1, display_order: 1)

    expect(room_type).to be_valid
  end

  %i[capacity base_price display_order].each do |attribute|
    it "#{attribute} が0の場合は登録できない" do
      room_type = build(:room_type, attribute => 0)

      expect(room_type).to be_invalid
      expect(room_type.errors[attribute]).to be_present
    end
  end
end
