require "rails_helper"

RSpec.describe RoomType, type: :model do
  it "定員1人、基本料金1円、表示順1は有効になる" do
    room_type = build(:room_type, capacity: 1, base_price: 1, display_order: 1)

    expect(room_type).to be_valid
  end

  it "表示順に小数は指定できない" do
    room_type = build(:room_type, display_order: "1.5")

    expect(room_type).to be_invalid
    expect(room_type.errors.of_kind?(:display_order, :not_an_integer)).to be(true)
  end

  %i[capacity base_price display_order].each do |attribute|
    [ 0, -1 ].each do |value|
      it "#{attribute} が #{value} の場合は無効になる" do
        room_type = build(:room_type, attribute => value)

        expect(room_type).to be_invalid
        expect(room_type.errors[attribute]).to be_present
      end
    end
  end

  describe "宿ごとの一意性" do
    let(:existing) { create(:room_type) }

    it "同じ宿では表示順が違っても同じ部屋名を使えない" do
      duplicate = build(:room_type, lodging: existing.lodging, name: existing.name)

      expect(duplicate).to be_invalid
      expect(duplicate.errors.of_kind?(:name, :taken)).to be(true)
    end

    it "同じ宿では部屋名が違っても同じ表示順を使えない" do
      duplicate = build(:room_type, lodging: existing.lodging, display_order: existing.display_order)

      expect(duplicate).to be_invalid
      expect(duplicate.errors.of_kind?(:display_order, :taken)).to be(true)
    end

    it "別の宿では同じ部屋名と表示順を使える" do
      other = build(:room_type, lodging: create(:lodging), name: existing.name, display_order: existing.display_order)

      expect(other).to be_valid
    end
  end
end
