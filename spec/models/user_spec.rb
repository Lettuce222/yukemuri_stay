require "rails_helper"

RSpec.describe User, type: :model do
  describe "退会" do
    it "予約済みの宿泊が1件でも残っていると退会できず、過去の予約者も変わらない" do
      user = create(:user)
      completed = create(:reservation, user:, status: :completed)
      reserved = create(:reservation, user:)

      expect(user.destroy).to be(false)
      expect(user.errors[:base]).to be_present
      expect(user.reload.reservations).to contain_exactly(completed, reserved)
    end

    it "宿泊済みとキャンセル済みだけなら退会でき、予約者を外して履歴を残す" do
      user = create(:user)
      completed = create(:reservation, user:, status: :completed)
      cancelled = create(:reservation, user:, status: :cancelled)
      other = create(:reservation)

      user.destroy!

      expect(User.exists?(user.id)).to be(false)
      expect(completed.reload).to have_attributes(user_id: nil, status: "completed", total_price: 13_200)
      expect(cancelled.reload).to have_attributes(user_id: nil, status: "cancelled")
      expect(other.reload.user_id).not_to be_nil
    end
  end

  it "メールアドレスの前後の空白を除き、小文字で保存する" do
    user = create(:user, email: " Taro@Example.test ")

    expect(user.reload.email).to eq("taro@example.test")
  end

  it "大文字と小文字だけが異なるメールアドレスでは重複登録できない" do
    create(:user, email: "taro@example.test")
    user = build(:user, email: "TARO@example.test")

    expect(user).to be_invalid
    expect(user.errors.of_kind?(:email, :taken)).to be(true)
  end

  it "パスワードを平文で保存せず、登録したパスワードだけを受け付ける" do
    user = create(:user, password: "Taro-123")
    saved_user = described_class.find(user.id)

    expect(saved_user.encrypted_password).not_to eq("Taro-123")
    expect(saved_user.valid_password?("Taro-123")).to be(true)
    expect(saved_user.valid_password?("Taro-124")).to be(false)
  end

  it "パスワードを再入力せずに氏名を変更でき、元のパスワードを使い続けられる" do
    user = described_class.find(create(:user, password: "Taro-123").id)

    user.update!(name: "山田一郎")

    expect(user.reload.name).to eq("山田一郎")
    expect(user.valid_password?("Taro-123")).to be(true)
  end

  describe "パスワードの文字数と文字種" do
    it "5文字では登録できない" do
      user = build(:user, password: "abc12")

      expect(user).to be_invalid
      expect(user.errors.of_kind?(:password, :too_short)).to be(true)
    end

    it "記号を含む6文字で登録できる" do
      expect(build(:user, password: "!Ab12~")).to be_valid
    end

    it "72文字で登録できる" do
      expect(build(:user, password: "a" * 72)).to be_valid
    end

    it "73文字では登録できない" do
      user = build(:user, password: "a" * 73)

      expect(user).to be_invalid
      expect(user.errors.of_kind?(:password, :too_long)).to be(true)
    end

    it "空白を含む場合は登録できない" do
      user = build(:user, password: "abc 123")

      expect(user).to be_invalid
      expect(user.errors.of_kind?(:password, :invalid)).to be(true)
    end

    it "全角文字を含む場合は登録できない" do
      user = build(:user, password: "Ａbc123")

      expect(user).to be_invalid
      expect(user.errors.of_kind?(:password, :invalid)).to be(true)
    end
  end
end
