require "rails_helper"

RSpec.describe "管理画面の宿管理", type: :request do
  it "選択肢にない宿タイプが送られたら、他の変更も保存せず入力画面を返す" do
    lodging = create(:lodging, name: "変更前")

    patch admin_lodging_path(lodging), params: { lodging: { name: "変更後", lodging_type: "unknown" } }

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include("変更後", "宿タイプを選択してください")
    expect(lodging.reload.name).to eq("変更前")
  end
end
