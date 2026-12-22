require "rails_helper"

RSpec.describe "管理画面の部屋タイプ管理", type: :system do
  let(:lodging) { create(:lodging) }
  let(:accessibility_tags) { %i[wcag2a wcag2aa wcag21a wcag21aa wcag22aa] }

  it "宿一覧の絞り込みを保って、宿の詳細から部屋タイプと画像を登録・編集・削除できる" do
    visit admin_lodging_path(lodging)
    click_link "部屋タイプ"
    expect(page).to have_text("登録された部屋タイプはありません。")
    click_link "＋ 登録（部屋タイプ）"
    expect(page).to have_field("部屋名")
    expect(page).to have_no_button("部屋タイプを削除")
    fill_in "部屋名", with: "山側の和室"
    fill_in "定員", with: 4
    fill_in "基本料金", with: 12000
    fill_in "説明", with: "露天風呂付き"
    expect(page).to have_field("表示順", with: "1")
    attach_file "画像", Rails.root.join("spec/fixtures/files/lodging.png")
    expect(page).to have_css("img[alt='部屋タイプの画像']")
    click_link "非表示"
    expect(page).to have_current_path(new_admin_lodging_room_type_path(lodging, status: "hidden"))
    expect(page).to have_css(".lodging-filter[aria-current]", text: "非表示")
    click_button "登録"

    expect(page).to have_text("部屋タイプを登録しました。")
    expect(page).to have_current_path(admin_lodging_room_types_path(lodging, status: "hidden"))
    expect(page).to have_css("#lodging_panel li p", exact_text: "定員 4人")
    expect(page).to have_css("#lodging_panel li p", exact_text: "13,200円")
    expect(page).to have_no_text("税込")
    expect(page).to have_no_text("大人1人・1泊あたり")
    expect(page).to have_no_text("表示順")
    expect(page).to have_no_button("部屋タイプを削除")
    expect(page).to have_text("露天風呂付き")
    expect(page).to have_css("#lodging_panel li img")

    click_link "山側の和室"
    expect(page).to have_field("基本料金", with: "12000")
    fill_in "部屋名", with: "川側の和室"
    click_button "画像を削除"
    click_button "保存"

    expect(page).to have_text("部屋タイプを更新しました。")
    expect(page).to have_text("川側の和室")
    expect(lodging.room_types.sole.image).not_to be_attached
    find("#lodging_panel [aria-label='画像なし']").click
    expect(page).to have_field("部屋名", with: "川側の和室")
    click_button "部屋タイプを削除"
    within("dialog[open]") do
      expect(page).to have_text("「川側の和室」を削除しますか？")
      click_button "キャンセル"
    end
    expect(page).to have_no_css("dialog[open]")
    click_button "部屋タイプを削除"
    click_button "削除する"

    expect(page).to have_text("部屋タイプを削除しました。")
    expect(page).to have_text("登録された部屋タイプはありません。")
    click_link "基本情報"
    expect(page).to have_current_path(admin_lodging_path(lodging, status: "hidden"))
  end

  it "狭い画面でも見出しと登録ボタンが横に並び、画像の有無で部屋名の位置がずれない", viewport: [ 320, 720 ] do
    create(:room_type, lodging:, display_order: 1, image: fixture_file_upload("lodging.png", "image/png"))
    create(:room_type, lodging:, display_order: 2)
    visit admin_lodging_room_types_path(lodging)

    within "#lodging_panel" do
      heading = find("h3", text: "部屋タイプ一覧").native.rect
      register = find_link("＋ 登録").native.rect
      expect(heading.x + heading.width).to be <= register.x
      expect(heading.y).to be_between(register.y, register.y + register.height)

      image = find("li img").native.rect
      placeholder = find("li span:has(> svg[aria-label='画像なし'])").native.rect
      expect([ image.width, image.height ]).to eq([ placeholder.width, placeholder.height ])
      expect(all("li h4", count: 2).map { |name| name.native.rect.x }.uniq.size).to eq(1)
    end
  end

  { "PC" => [ 1280, 900 ], "スマートフォン" => [ 390, 844 ] }.each do |device, viewport|
    it "#{device}で一覧・削除確認・登録・編集・入力エラーにaxeの違反がない", viewport: viewport do
      room_type = create(:room_type, lodging:, display_order: 3)
      visit admin_lodging_room_types_path(lodging)
      expect(page).to have_link(room_type.name, href: edit_admin_lodging_room_type_path(lodging, room_type))
      expect(page).to be_axe_clean.according_to(*accessibility_tags)

      visit new_admin_lodging_room_type_path(lodging)
      expect(page).to have_field("表示順", with: "4")
      expect(page).to have_no_button("部屋タイプを削除")
      name = find_field("部屋名").native.rect
      register = find_button("登録").native.rect
      expect(register.x + register.width).to be_within(1).of(name.x + name.width)
      expect(page).to be_axe_clean.according_to(*accessibility_tags)

      visit edit_admin_lodging_room_type_path(lodging, room_type)
      expect(page).to have_field("部屋名", with: room_type.name)
      remove = find_button("部屋タイプを削除").native.rect
      cancel = find_link("キャンセル").native.rect
      save = find_button("保存").native.rect
      expect(remove.x).to be_within(1).of(name.x)
      expect(save.x).to be_within(1).of(register.x)
      if device == "スマートフォン"
        [ register, save, cancel, remove ].each do |button|
          expect(button.width).to be_within(1).of(name.width)
        end
        expect(save.y + save.height).to be <= cancel.y
        expect(cancel.y + cancel.height).to be <= remove.y
      else
        expect(save.width).to be_between(88, 116)
        expect(cancel.width).to eq(save.width)
        expect(remove.width).to eq(78)
        expect(cancel.x - (remove.x + remove.width)).to be > save.x - (cancel.x + cancel.width)
        expect(cancel.x + cancel.width).to be <= save.x
        expect(remove.y).to eq(save.y)
      end
      expect(page).to be_axe_clean.according_to(*accessibility_tags)

      click_button "部屋タイプを削除"
      expect(page).to have_button("削除する")
      expect(page).to be_axe_clean.according_to(*accessibility_tags)
      click_button "キャンセル"

      fill_in "部屋名", with: " "
      click_button "保存"
      expect(page).to have_text("部屋名を入力してください")
      expect(page).to be_axe_clean.according_to(*accessibility_tags)
    end
  end
end
