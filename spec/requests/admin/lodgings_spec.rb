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

  it "新規登録時は宿タイプを日本語で選択でき、登録後は非表示で一覧に載る" do
    get new_admin_lodging_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("旅館", "民宿", "ホテル")

    post admin_lodgings_path, params: { lodging: attributes_for(:lodging, lodging_type: "minshuku") }

    expect(response).to redirect_to(admin_lodgings_path)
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

    expect(response).to redirect_to(admin_lodgings_path)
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
