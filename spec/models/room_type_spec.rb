require "rails_helper"

RSpec.describe RoomType, type: :model do
  let(:room_type) { create(:room_type) }

  it "定員1人、基本料金1円、表示順1で登録できる" do
    expect(create(:room_type, capacity: 1, base_price: 1, display_order: 1)).to be_persisted
  end

  it "表示順に小数は指定できない" do
    room_type = build(:room_type, display_order: "1.5")

    expect(room_type).to be_invalid
    expect(room_type.errors.of_kind?(:display_order, :not_an_integer)).to be(true)
  end

  %i[capacity base_price display_order].each do |attribute|
    [ 0, -1 ].each do |value|
      it "#{attribute} が #{value} の場合はモデルとDBの両方で登録を拒否する" do
        invalid_room_type = build(:room_type, attribute => value)

        expect(invalid_room_type).to be_invalid
        expect(invalid_room_type.errors[attribute]).to be_present
        expect { invalid_room_type.save!(validate: false) }.to raise_error(ActiveRecord::StatementInvalid) { |error|
          expect(error.cause).to be_a(PG::CheckViolation)
        }
      end
    end
  end

  it "同じ宿では表示順が違っても同じ部屋名をDBに登録できない" do
    duplicate = build(:room_type, lodging: room_type.lodging, name: room_type.name)

    expect { duplicate.save!(validate: false) }.to raise_error(ActiveRecord::RecordNotUnique)
  end

  it "同じ宿では部屋名が違っても同じ表示順をDBに登録できない" do
    duplicate = build(:room_type, lodging: room_type.lodging, display_order: room_type.display_order)

    expect { duplicate.save!(validate: false) }.to raise_error(ActiveRecord::RecordNotUnique)
  end

  it "別の宿では同じ部屋名と表示順を登録できる" do
    other = create(:room_type, name: room_type.name, display_order: room_type.display_order)

    expect(other.lodging).not_to eq(room_type.lodging)
  end
end
