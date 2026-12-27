require "rails_helper"

RSpec.describe "管理画面の画像入力", type: :system do
  let(:lodging) { create(:lodging) }
  let(:image) { Rails.root.join("spec/fixtures/files/lodging.png") }

  def retry_with_image(name_field, submit)
    fill_in name_field, with: " "
    attach_file "画像", image
    click_button submit

    expect(page).to have_text("#{name_field}を入力してください")
    expect(find_field("画像").value).to end_with(image.basename.to_s)
    expect(page).to have_css("img[data-image-preview-target='preview'][src^='blob:']")
    fill_in name_field, with: "修正後の名前"
    click_button submit
    expect(page).to have_text(/(登録|更新)しました。/)
  end

  it "宿の新規登録で入力エラーになっても画像を選び直さず登録できる" do
    visit new_admin_lodging_path
    select "旅館", from: "宿タイプ"
    select "群馬県", from: "都道府県"
    fill_in "住所（市区町村以降）", with: "草津町"
    fill_in "電話番号", with: "0279-00-0000"
    fill_in "説明文", with: "温泉旅館"

    retry_with_image("宿名", "登録")
    expect(Lodging.sole.image.download).to eq(image.binread)
  end

  it "宿の編集で入力エラーになっても画像を選び直さず保存できる" do
    visit edit_admin_lodging_path(lodging)
    retry_with_image("宿名", "保存")
    expect(lodging.reload.image.download).to eq(image.binread)
  end

  it "部屋タイプの新規登録で入力エラーになっても画像を選び直さず登録できる" do
    visit new_admin_lodging_room_type_path(lodging)
    fill_in "定員", with: 2
    fill_in "基本料金", with: 10000

    retry_with_image("部屋名", "登録")
    expect(lodging.room_types.sole.image.download).to eq(image.binread)
  end

  it "部屋タイプの編集で不正な画像は解除し、選び直した画像は次の入力エラーでも維持する" do
    room_type = create(:room_type, lodging:)
    visit edit_admin_lodging_room_type_path(lodging, room_type)
    attach_file "画像", Rails.root.join("spec/fixtures/files/unsupported.txt")
    click_button "保存"
    expect(page).to have_text("画像はJPEG、PNG、WebP")
    expect(find_field("画像").value).to be_empty

    retry_with_image("部屋名", "保存")
    expect(room_type.reload.image.download).to eq(image.binread)
  end

  it "入力エラー後に画像の選択を解除でき、別の宿の登録画面には選択を引き継がない" do
    other = create(:lodging, name: "別の宿")
    visit new_admin_lodging_room_type_path(lodging)
    fill_in "部屋名", with: " "
    fill_in "定員", with: 2
    fill_in "基本料金", with: 10000
    attach_file "画像", image
    click_button "登録"
    expect(page).to have_text("部屋名を入力してください")

    click_button "選択を解除"
    expect(find_field("画像").value).to be_empty
    expect(page).to have_no_css("img[alt='部屋タイプの画像']")
    attach_file "画像", image
    click_link "宿一覧", exact: true
    click_link other.name
    click_link "部屋タイプ"
    click_link "＋ 登録（部屋タイプ）"
    expect(page).to have_current_path(new_admin_lodging_room_type_path(other))
    expect(find_field("画像").value).to be_empty
  end
end
