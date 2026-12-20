require "rails_helper"

RSpec.describe "管理画面の宿管理", type: :request do
  it "宿名または都道府県の部分一致と表示状態を組み合わせて絞り込む" do
    create(:lodging, name: "長野の湯", prefecture: "群馬県", visible: true)
    create(:lodging, name: "山の宿", prefecture: "長野県", visible: true)
    create(:lodging, name: "非公開の宿", prefecture: "長野県")
    create(:lodging, name: "海の宿", prefecture: "静岡県", visible: true)

    get admin_lodgings_path, params: { q: "長野", status: "visible" }

    expect(response.body).to include("長野の湯", "山の宿")
    expect(response.body).not_to include("非公開の宿")
    expect(response.body).not_to include("海の宿")
  end

  it "宿の詳細から一覧内の別の宿や管理メニューの各画面へ移動できる" do
    lodging = create(:lodging)
    other = create(:lodging, name: "山の宿")

    get admin_lodging_path(lodging)
    expect(response).to have_http_status(:ok)
    expect(response.body).to include(lodging.phone_number, edit_admin_lodging_path(lodging), admin_lodging_path(other))

    [ admin_reservations_path, admin_users_path, admin_lodgings_path ].each do |path|
      expect(response.body).to include(%(href="#{path}"))
      get path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include('aria-label="管理メニューを開く"')
    end
  end

  it "一覧に開閉用のフレームを用意し、閉じるときは一覧を再描画しない" do
    lodging = create(:lodging)
    get admin_lodgings_path

    expect(response.body).to include('id="lodging_panel"', 'data-turbo-frame="lodging_panel"', lodging.name)
    get admin_lodgings_path, headers: { "Turbo-Frame" => "lodging_panel" }

    expect(response.body).to include('id="lodging_panel"')
    expect(response.body).not_to include('id="lodging_list"', lodging.name)
  end

  it "詳細を開いたまま表示状態を切り替えると、選択中の宿が対象外でも一覧だけを返す" do
    selected = create(:lodging, name: "選択中の宿", visible: true)
    hidden = create(:lodging, name: "非表示の宿")

    get admin_lodging_path(selected, status: "hidden"), headers: { "Turbo-Frame" => "lodging_list" }

    expect(response.body).to include('id="lodging_list"', hidden.name)
    expect(response.body).not_to include('id="lodging_panel"', selected.name)
  end

  it "宿を切り替えるときは詳細パネルだけを返す" do
    lodging = create(:lodging)
    other = create(:lodging, name: "山の宿")

    get admin_lodging_path(lodging), headers: { "Turbo-Frame" => "lodging_panel" }

    expect(response.body).to include('id="lodging_panel"', lodging.phone_number)
    expect(response.body).not_to include(other.name)
  end

  it "パネルでの保存後は絞り込みを維持し、詳細と一覧を更新する" do
    lodging = create(:lodging)
    filters = { q: "群馬", status: "hidden" }
    headers = { "Turbo-Frame" => "lodging_panel" }

    patch admin_lodging_path(lodging, filters), params: { lodging: { visible: "1" } }, headers: headers

    expect(response).to redirect_to(admin_lodging_path(lodging, filters))
    follow_redirect!(headers: headers)
    expect(response.body).to include('id="lodging_panel"', lodging.name, "宿を更新しました。")
    expect(response.body).to include('target="lodging_list"', "条件に合う宿はありません。")
  end

  it "新規登録時は宿タイプを日本語で選択でき、登録後は非表示の宿の詳細を開く" do
    get new_admin_lodging_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("旅館", "民宿", "ホテル")

    post admin_lodgings_path, params: { lodging: attributes_for(:lodging, lodging_type: "minshuku") }

    expect(response).to redirect_to(admin_lodging_path(Lodging.last))
    expect(Lodging.last).to be_minshuku
    follow_redirect!
    expect(response.body).to include("湯けむり荘", "民宿", "非表示")
  end

  it "選択肢にない宿タイプでは保存せず、入力値とエラーを表示する" do
    expect {
      post admin_lodgings_path, params: { lodging: attributes_for(:lodging, lodging_type: "unknown") }
    }.not_to change(Lodging, :count)

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include("湯けむり荘", "宿タイプを選択してください")
  end

  it "編集で宿タイプと表示設定を変更できる" do
    lodging = create(:lodging)
    get edit_admin_lodging_path(lodging)
    expect(response).to have_http_status(:ok)

    patch admin_lodging_path(lodging), params: { lodging: { lodging_type: "hotel", visible: "1" } }

    expect(response).to redirect_to(admin_lodging_path(lodging))
    follow_redirect!
    expect(response.body).to include("ホテル", "表示中")
  end

  it "入力エラーがあるときは宿の変更を保存せず、修正できるよう入力値を残す" do
    lodging = create(:lodging, name: "変更前")

    patch admin_lodging_path(lodging), params: { lodging: { name: "変更後", address: "" } }

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include("変更後", "住所を入力してください")
    expect(lodging.reload.name).to eq("変更前")
  end

  it "選択した宿だけを削除し、絞り込み中の一覧に戻る" do
    lodging = create(:lodging)
    other = create(:lodging)
    filters = { q: "群馬", status: "hidden" }

    delete admin_lodging_path(lodging, filters)

    expect(response).to redirect_to(admin_lodgings_path(filters))
    expect(Lodging.all).to contain_exactly(other)
  end
end
