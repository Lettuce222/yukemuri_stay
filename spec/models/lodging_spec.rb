require "rails_helper"

RSpec.describe Lodging, type: :model do
  it "宿名の部分一致では % と _ を文字として扱い、都道府県で絞り込める" do
    lodging = create(:lodging, name: "100%_温泉宿", prefecture: "長野県")
    create(:lodging, name: "100%_温泉宿", prefecture: "群馬県")
    create(:lodging, name: "100%温泉宿", prefecture: "長野県")
    create(:lodging, name: "100_温泉宿", prefecture: "長野県")

    expect(described_class.filtered_by(name: "%_", prefecture: "長野県")).to contain_exactly(lodging)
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

  it "宿を削除すると、その宿の部屋タイプだけがすべて削除される" do
    lodging = create(:lodging)
    create_list(:room_type, 2, lodging: lodging)
    other_room_type = create(:room_type)

    lodging.destroy!

    expect(RoomType.all).to contain_exactly(other_room_type)
  end
end
