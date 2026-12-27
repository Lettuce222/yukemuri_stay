require "rails_helper"

RSpec.describe "管理画面の宿管理", type: :system do
  let(:accessibility_tags) { %i[wcag2a wcag2aa wcag21a wcag21aa wcag22aa] }

  { "PC" => [ 1280, 900 ], "スマートフォン" => [ 390, 844 ] }.each do |device, viewport|
    it "#{device}で宿の一覧、詳細、削除確認にaxeの違反がない", viewport: viewport do
      lodging = create(:lodging)

      visit admin_lodgings_path
      expect(page).to have_link(lodging.name)
      expect(page).to be_axe_clean.according_to(*accessibility_tags)

      click_link lodging.name
      expect(page).to have_link("基本情報を編集")
      expect(page).to have_no_field("宿名で検索")
      expect(page).to be_axe_clean.according_to(*accessibility_tags)

      click_button "宿を削除"
      expect(page).to have_button("削除する")
      expect(page).to be_axe_clean.according_to(*accessibility_tags)
    end

    it "#{device}で宿の登録・編集フォームと入力エラーにaxeの違反がない", viewport: viewport do
      lodging = create(:lodging)

      visit new_admin_lodging_path
      expect(page).to have_button("登録")
      expect(page).to be_axe_clean.according_to(*accessibility_tags)

      visit edit_admin_lodging_path(lodging)
      expect(page).to have_field("宿名", with: lodging.name)
      expect(page).to be_axe_clean.according_to(*accessibility_tags)

      fill_in "宿名", with: " "
      click_button "保存"
      expect(page).to have_text("宿名を入力してください")
      expect(page).to be_axe_clean.according_to(*accessibility_tags)
    end
  end

  it "宿を登録すると詳細が表示され、宿一覧に戻って表示状態で絞り込める" do
    visit admin_lodgings_path
    click_link "＋ 登録（宿）", exact_text: "＋ 登録"

    fill_in "宿名", with: "山の宿"
    select "民宿", from: "宿タイプ"
    select "長野県", from: "都道府県", exact: true
    fill_in "住所（市区町村以降）", with: "松本市安曇"
    fill_in "電話番号", with: "0263-00-0000"
    fill_in "説明文", with: "山を望む部屋があります。"
    click_button "登録"

    expect(page).to have_text("宿を登録しました。")
    expect(page).to have_text("山を望む部屋があります。")
    click_link "← 宿一覧"
    click_link "表示中"
    expect(page).to have_text("条件に合う宿はありません。")

    click_link "非表示"
    expect(page).to have_link("山の宿")
    expect(page).to have_no_text("山を望む部屋があります。")
  end

  it "絞り込んだ宿一覧から詳細を開き、宿一覧に戻るとすべての宿が表示される" do
    lodging = create(:lodging, name: "山の宿")
    create(:lodging, name: "山の旅館")
    create(:lodging, name: "海の宿")

    visit admin_lodgings_path
    fill_in "宿名で検索", with: "山"
    click_button "検索"
    expect(page).to have_no_link("海の宿")
    click_link lodging.name

    expect(page).to have_current_path(admin_lodging_path(lodging))
    expect(page).to have_link("基本情報を編集")
    expect(page).to have_link("宿一覧", exact: true)
    expect(page).to have_no_link("山の旅館")

    click_link "← 宿一覧"
    expect(page).to have_current_path(admin_lodgings_path)
    expect(page).to have_field("宿名で検索", with: "")
    expect(page).to have_link(lodging.name)
    expect(page).to have_link("山の旅館")
    expect(page).to have_link("海の宿")
  end

  it "宿の画像は削除を取り消すことができ、変更を保存したときだけ削除される" do
    lodging = create(:lodging, image: fixture_file_upload("lodging.png", "image/png"))
    visit edit_admin_lodging_path(lodging)

    click_button "画像を削除"
    expect(page).to have_no_css("img[alt='宿の画像']")
    fill_in "宿名", with: " "
    click_button "保存"
    expect(page).to have_text("宿名を入力してください")
    expect(page).to have_text("保存すると画像が削除されます。")
    expect(lodging.reload.image).to be_attached

    click_button "削除を取り消す"
    expect(page).to have_css("img[alt='宿の画像']")
    fill_in "宿名", with: lodging.name
    click_button "画像を削除"
    click_button "保存"

    expect(page).to have_text("宿を更新しました。")
    expect(lodging.reload.image).not_to be_attached
  end
end
