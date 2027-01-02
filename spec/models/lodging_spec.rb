require "rails_helper"

RSpec.describe Lodging, type: :model do
  it "予約履歴のある宿は削除できず、ほかの部屋タイプと在庫も残る" do
    lodging = create(:lodging, visible: true)
    other = create(:room_type, lodging:)
    inventory = create(:room_inventory, room_type: other)
    booked = create(:room_type, lodging:)
    reservation = create(:reservation, room_type: booked, status: :completed)

    expect(lodging.destroy).to be(false)
    expect(lodging.reload.room_types).to contain_exactly(other, booked)
    expect(other.reload.room_inventories).to contain_exactly(inventory)
    expect(reservation.reload.room_type).to eq(booked)
  end

  it "宿名の部分一致では % と _ を文字として扱い、都道府県で絞り込める" do
    lodging = create(:lodging, name: "100%_温泉宿", prefecture: "長野県")
    create(:lodging, name: "100%_温泉宿", prefecture: "群馬県")
    create(:lodging, name: "100%温泉宿", prefecture: "長野県")
    create(:lodging, name: "100_温泉宿", prefecture: "長野県")

    expect(described_class.filtered_by(name: "%_", prefecture: "長野県")).to contain_exactly(lodging)
  end

  it "表示状態が指定されたときだけ表示中・非表示の宿を絞り込む" do
    visible = create(:lodging, visible: true)
    hidden = create(:lodging, visible: false)

    expect(described_class.filtered_by(status: "visible")).to contain_exactly(visible)
    expect(described_class.filtered_by(status: "hidden")).to contain_exactly(hidden)
    expect(described_class.filtered_by).to contain_exactly(visible, hidden)
  end

  it "対応していない形式のファイルは宿の画像として登録できない" do
    lodging = build(:lodging)
    lodging.image.attach(io: StringIO.new("text"), filename: "note.txt", content_type: "text/plain")

    expect(lodging).to be_invalid
    expect(lodging.errors.of_kind?(:image, :unsupported_format)).to be(true)
  end

  it "新規登録時は既定で非表示になる" do
    expect(create(:lodging).reload.visible).to be(false)
  end

  it "宿を削除すると、その宿の部屋タイプと在庫だけがすべて削除される" do
    lodging = create(:lodging)
    create_list(:room_type, 2, lodging: lodging).each do |room_type|
      create(:room_inventory, room_type:)
    end
    other_room_type = create(:room_type)
    other_inventory = create(:room_inventory, room_type: other_room_type)

    lodging.destroy!

    expect(RoomType.all).to contain_exactly(other_room_type)
    expect(RoomInventory.all).to contain_exactly(other_inventory)
  end
end
