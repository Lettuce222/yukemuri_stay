require "rails_helper"

RSpec.describe "管理画面の宿管理", type: :system do
  it "宿を登録し、表示状態を絞り込んでも詳細を保ち、一覧から開き直せる" do
    visit admin_lodgings_path
    click_link "宿を登録"

    within "#lodging_panel" do
      fill_in "宿名", with: "山の宿"
      select "民宿", from: "宿タイプ"
      select "長野県", from: "都道府県"
      fill_in "住所（市区町村以降）", with: "松本市安曇"
      fill_in "電話番号", with: "0263-00-0000"
      fill_in "説明文", with: "山を望む部屋があります。"
      click_button "登録する"
    end

    expect(page).to have_text("宿を登録しました。")
    click_link "表示中"
    expect(page).to have_text("条件に合う宿はありません。")
    expect(page).to have_text("山を望む部屋があります。")

    click_link "非表示"
    expect(page).to have_link("山の宿")
    click_link "詳細を閉じる"
    expect(page).to have_no_text("山を望む部屋があります。")
    click_link "山の宿"
    expect(page).to have_text("山を望む部屋があります。")
  end
end
