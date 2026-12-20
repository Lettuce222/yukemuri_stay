require "rails_helper"

RSpec.describe Lodging, type: :model do
  it "新規登録時は既定で非表示になる" do
    expect(create(:lodging).reload.visible).to be(false)
  end
end
