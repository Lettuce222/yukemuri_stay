require "rails_helper"

RSpec.describe Lodging, type: :model do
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
