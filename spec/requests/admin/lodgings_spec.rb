require "rails_helper"

RSpec.describe "管理画面の宿管理", type: :request do
  it "宿名・都道府県・表示状態で絞り込んだ宿だけを一覧に表示する" do
    lodging = create(:lodging, name: "山の宿", prefecture: "群馬県", visible: true)
    create(:lodging, name: "川の宿", prefecture: "群馬県", visible: true)
    create(:lodging, name: "山の宿", prefecture: "長野県", visible: true)
    create(:lodging, name: "山の宿", prefecture: "群馬県", visible: false)

    get admin_lodgings_path, params: { name: " 山 ", prefecture: "群馬県", status: "visible" }

    rows = response.parsed_body.css("main a.lodging-row")
    expect(rows.map { |row| row["href"] }).to eq([ admin_lodging_path(lodging) ])
  end

  it "選択肢にない宿タイプが送られたら、他の変更も保存せず入力画面を返す" do
    lodging = create(:lodging, name: "変更前")

    patch admin_lodging_path(lodging), params: { lodging: { name: "変更後", lodging_type: "unknown" } }

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include("変更後", "宿タイプを選択してください")
    expect(lodging.reload.name).to eq("変更前")
  end
end
