require "rails_helper"

RSpec.describe "管理画面の部屋タイプ管理", type: :request do
  let(:lodging) { create(:lodging) }

  it "親の宿が存在しない場合は部屋タイプの登録画面を開けない" do
    get new_admin_lodging_room_type_path(lodging_id: -1)

    expect(response).to have_http_status(:not_found)
  end

  it "選んだ宿の部屋タイプだけを表示順に並べる" do
    create(:room_type, lodging:, name: "洋室", display_order: 2)
    create(:room_type, lodging:, name: "和室", display_order: 1)
    create(:room_type, name: "別の宿の部屋")

    get admin_lodging_room_types_path(lodging)

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.css("#lodging_panel h4").map(&:text)).to eq(%w[和室 洋室])
  end

  it "フォームに別の宿のIDを指定してもURLの宿に登録する" do
    other = create(:lodging)
    create(:room_type, lodging: other, name: "和室", display_order: 1)

    post admin_lodging_room_types_path(lodging), params: {
      room_type: attributes_for(:room_type, lodging_id: other.id, name: "和室", display_order: 1)
    }

    expect(response).to redirect_to(admin_lodging_room_types_path(lodging))
    expect(lodging.room_types.sole.name).to eq("和室")
  end

  it "別の宿の部屋タイプは編集・更新・削除できない" do
    other = create(:room_type, name: "和室")

    get edit_admin_lodging_room_type_path(lodging, other)
    expect(response).to have_http_status(:not_found)

    patch admin_lodging_room_type_path(lodging, other), params: { room_type: { name: "洋室" } }
    expect(response).to have_http_status(:not_found)

    delete admin_lodging_room_type_path(lodging, other)
    expect(response).to have_http_status(:not_found)
    expect(other.reload.name).to eq("和室")
  end

  it "同じ宿で部屋名や表示順が重複したら保存せずエラーを表示する" do
    create(:room_type, lodging:, name: "和室", display_order: 1)

    expect {
      post admin_lodging_room_types_path(lodging), params: {
        room_type: attributes_for(:room_type, name: "和室", display_order: 1)
      }
    }.not_to change(RoomType, :count)

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include("部屋名はこの宿ですでに使われています", "表示順はこの宿ですでに使われています")
  end

  it "DBに保存できない大きさの数値には入力エラーを返す" do
    post admin_lodging_room_types_path(lodging), params: {
      room_type: attributes_for(:room_type, base_price: 2**31, display_order: 2**31)
    }

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include("基本料金（円・税抜）は2147483647以下", "表示順は2147483647以下")
  end

  it "不正な数値や画像形式では他の変更も保存しない" do
    room_type = create(:room_type, lodging:, name: "和室")
    file = Rack::Test::UploadedFile.new(StringIO.new("text"), "text/plain", original_filename: "note.txt")

    patch admin_lodging_room_type_path(lodging, room_type), params: {
      room_type: { name: "洋室", capacity: 0, base_price: "1.5", display_order: "", image: file }
    }

    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include("定員（人）は1以上", "基本料金（円・税抜）は整数", "表示順は数値", "画像はJPEG、PNG、WebP")
    expect(room_type.reload.name).to eq("和室")
  end
end
