require "rails_helper"

RSpec.describe RoomType, type: :model do
  let(:room_type) { create(:room_type) }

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
