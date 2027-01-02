require "rails_helper"

RSpec.describe Reservation, type: :model do
  describe "宿泊日と泊数" do
    before { travel_to Time.zone.local(2027, 1, 1, 12) }

    it "当日からは予約できない" do
      expect(build(:reservation, check_in_date: Date.current)).to be_invalid
    end

    it "翌日から1泊でき、チェックアウト日は宿泊日に含まない" do
      reservation = build(:reservation, check_in_date: Date.tomorrow, night_count: 1)

      expect(reservation).to be_valid
      expect(reservation.stay_dates.to_a).to eq([ Date.new(2027, 1, 2) ])
    end

    it "90日後から5泊できる" do
      expect(build(:reservation, check_in_date: Date.current + 90, night_count: 5)).to be_valid
    end

    it "91日後からは予約できない" do
      expect(build(:reservation, check_in_date: Date.current + 91)).to be_invalid
    end

    it "0泊では予約できない" do
      expect(build(:reservation, night_count: 0)).to be_invalid
    end

    it "6泊では予約できない" do
      expect(build(:reservation, night_count: 6)).to be_invalid
    end
  end

  describe "宿泊人数" do
    it "子どもだけで予約できる" do
      expect(build(:reservation, adult_count: 0, child_count: 1)).to be_valid
    end

    it "大人も子どももいない場合は予約できない" do
      expect(build(:reservation, adult_count: 0, child_count: 0)).to be_invalid
    end

    it "大人と子どもの合計が定員ちょうどなら予約できる" do
      reservation = build(:reservation, adult_count: 2, child_count: 2)
      reservation.room_type.capacity = 4

      expect(reservation).to be_valid
    end

    it "子どもを含めて定員を超える場合は予約できない" do
      reservation = build(:reservation, adult_count: 2, child_count: 3)
      reservation.room_type.capacity = 4

      expect(reservation).to be_invalid
    end
  end

  describe "予約受付状態" do
    it "非公開の宿は予約できない" do
      reservation = build(:reservation)
      reservation.room_type.lodging.visible = false

      expect(reservation).to be_invalid
    end

    it "予約受付を停止した部屋タイプは予約できない" do
      reservation = build(:reservation)
      reservation.room_type.reservable = false

      expect(reservation).to be_invalid
    end
  end

  describe "料金計算" do
    it "子どもの単価と全泊分の合計に対する消費税でそれぞれ端数を切り捨てる" do
      reservation = build(:reservation, adult_count: 1, child_count: 1, night_count: 2)
      reservation.room_type.base_price = 12_005

      expect(reservation.calculate_total_price).to eq(44_897)
    end

    it "基本料金が1円で子どもだけの場合は0円になる" do
      reservation = build(:reservation, adult_count: 0, child_count: 1)
      reservation.room_type.base_price = 1

      expect(reservation.calculate_total_price).to eq(0)
    end
  end

  it "新しい予約は予約済みとして保存され、予約者と部屋タイプから参照できる" do
    reservation = create(:reservation)

    expect(reservation.reload).to be_reserved
    expect(reservation.user.reservations).to include(reservation)
    expect(reservation.room_type.reservations).to include(reservation)
  end

  it "予約者を指定せずに新しい予約を作成できない" do
    reservation = build(:reservation, user: nil)

    expect(reservation).to be_invalid
    expect(reservation.errors.of_kind?(:user, :blank)).to be(true)
  end

  it "予約済みの予約から予約者を外すとDBのCHECK制約に違反する" do
    reservation = create(:reservation)

    expect {
      reservation.update_column(:user_id, nil)
    }.to raise_error(ActiveRecord::StatementInvalid) do |error|
      expect(error.cause).to be_a(PG::CheckViolation)
    end
  end

  it "宿泊済みの予約は予約者を外しても残せる" do
    reservation = create(:reservation, status: :completed)

    reservation.update!(user: nil)

    expect(reservation.reload.user_id).to be_nil
  end

  it "キャンセル済みの予約は予約者を外しても残せる" do
    reservation = create(:reservation, status: :cancelled)

    reservation.update!(user: nil)

    expect(reservation.reload.user_id).to be_nil
  end
end
