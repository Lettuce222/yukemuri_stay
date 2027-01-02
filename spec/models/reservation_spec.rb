require "rails_helper"

RSpec.describe Reservation, type: :model do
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
