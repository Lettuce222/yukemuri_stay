require "rails_helper"

RSpec.describe Lodging, type: :model do
  it "新規登録時は既定で非表示になる" do
    expect(create(:lodging).reload.visible).to be(false)
  end

  it "国際電話番号と新しい宿タイプをそのまま保存できる" do
    lodging = create(:lodging, phone_number: "+81 279-00-0000", lodging_type: "貸別荘")

    expect(lodging.reload).to have_attributes(phone_number: "+81 279-00-0000", lodging_type: "貸別荘")
  end

  %i[name prefecture address phone_number lodging_type description].each do |attribute|
    it "#{attribute} が空白の場合は登録できない" do
      lodging = build(:lodging, attribute => " ")

      expect(lodging).to be_invalid
      expect(lodging.errors.of_kind?(attribute, :blank)).to be(true)
    end
  end

  it "画像を1枚添付できる" do
    expect(described_class.reflect_on_attachment(:image).macro).to eq(:has_one_attached)
  end
end
