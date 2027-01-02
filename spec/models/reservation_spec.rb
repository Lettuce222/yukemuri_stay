require "rails_helper"
require "timeout"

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

  describe "予約確定" do
    let(:room_type) { create(:room_type, lodging: create(:lodging, visible: true)) }
    let(:reservation) { build(:reservation, room_type:, night_count: 2) }
    let!(:first_night) { create(:room_inventory, room_type:, remaining_rooms: 2) }

    it "対象の部屋タイプだけを宿泊日ごとに1室減らし、確定時の税込金額を保持する" do
      second = create(:room_inventory, room_type:, stay_date: Date.tomorrow + 1)
      checkout = create(:room_inventory, room_type:, stay_date: Date.tomorrow + 2)
      other = create(:room_inventory)
      reservation.total_price = 1
      RoomType.find(room_type.id).update!(base_price: 10_000)

      reservation.reserve!
      room_type.reload.update!(base_price: 15_000)

      expect(reservation.reload.total_price).to eq(22_000)
      expect(first_night.reload.remaining_rooms).to eq(1)
      expect(second.reload.remaining_rooms).to eq(0)
      expect(checkout.reload.remaining_rooms).to eq(1)
      expect(other.reload.remaining_rooms).to eq(1)
    end

    it "子どもだけの0円の予約でも1室確保する" do
      room_type.update!(base_price: 1)
      booking = build(:reservation, room_type:, adult_count: 0, child_count: 1)

      booking.reserve!

      expect(booking.reload.total_price).to eq(0)
      expect(first_night.reload.remaining_rooms).to eq(1)
    end

    it "見積もり後に受付を停止した部屋タイプは予約できない" do
      booking = build(:reservation, room_type:)
      RoomType.find(room_type.id).update!(reservable: false)

      expect { booking.reserve! }.to raise_error(ActiveRecord::RecordInvalid)
      expect(first_night.reload.remaining_rooms).to eq(2)
    end

    it "1日でも満室なら予約は成立せず、ほかの日の在庫も減らない" do
      create(:room_inventory, room_type:, stay_date: Date.tomorrow + 1, remaining_rooms: 0)

      expect { reservation.reserve! }.to raise_error(Reservation::InsufficientInventoryError)
      expect(room_type.reservations).to be_empty
      expect(first_night.reload.remaining_rooms).to eq(2)
    end

    it "1日でも在庫が未登録なら予約できない" do
      expect { reservation.reserve! }.to raise_error(Reservation::InsufficientInventoryError)
      expect(first_night.reload.remaining_rooms).to eq(2)
    end

    it "2泊目の更新に失敗すると、予約と1泊目の減算も取り消す" do
      second = create(:room_inventory, room_type:, stay_date: Date.tomorrow + 1)
      allow(reservation).to receive(:locked_inventories).and_return([ first_night, second ])
      allow(second).to receive(:update!).and_raise(ActiveRecord::RecordNotSaved)

      expect { reservation.reserve! }.to raise_error(ActiveRecord::RecordNotSaved)
      expect(room_type.reservations).to be_empty
      expect(first_night.reload.remaining_rooms).to eq(2)
    end

    it "確定した予約を再度確定しても在庫は減らない" do
      booking = build(:reservation, room_type:)
      booking.reserve!

      expect { booking.reserve! }.to raise_error(Reservation::InvalidStatusError)
      expect(first_night.reload.remaining_rooms).to eq(1)
    end
  end

  describe "キャンセルと宿泊完了" do
    let(:room_type) { create(:room_type, lodging: create(:lodging, visible: true)) }
    let(:check_in_date) { Date.new(2027, 1, 10) }
    let(:reservation) { create(:reservation, room_type:, check_in_date:, night_count: 2) }
    let(:first) { create(:room_inventory, room_type:, stay_date: check_in_date, remaining_rooms: 0) }
    let(:second) { create(:room_inventory, room_type:, stay_date: check_in_date + 1, remaining_rooms: 1) }

    before do
      travel_to Time.zone.local(2027, 1, 9, 12)
      reservation
      first
      second
    end

    it "前日までにキャンセルすると全泊分の在庫が戻り、再送しても二重に戻らない" do
      expect(reservation).to be_cancellable

      reservation.cancel!
      reservation.cancel!

      expect(reservation.reload).to be_cancelled
      expect(first.reload.remaining_rooms).to eq(1)
      expect(second.reload.remaining_rooms).to eq(2)
    end

    it "チェックイン当日はユーザーによるキャンセルを受け付けない" do
      travel_to check_in_date

      expect(reservation).not_to be_cancellable
      expect { reservation.cancel! }.to raise_error(Reservation::InvalidStatusError)
      expect(reservation.reload).to be_reserved
      expect(first.reload.remaining_rooms).to eq(0)
    end

    it "管理者は宿泊期間後にもキャンセルでき、過去の宿泊日も在庫が戻る" do
      travel_to check_in_date + 3

      reservation.cancel!(by_admin: true)

      expect(reservation.reload).to be_cancelled
      expect(first.reload.remaining_rooms).to eq(1)
      expect(second.reload.remaining_rooms).to eq(2)
    end

    it "在庫レコードが一部欠けている場合はキャンセルを中止する" do
      second.destroy!

      expect { reservation.cancel! }.to raise_error(Reservation::MissingInventoryError)
      expect(reservation.reload).to be_reserved
      expect(first.reload.remaining_rooms).to eq(0)
    end

    it "2泊目の在庫返却に失敗したらステータスと1泊目の返却を元に戻す" do
      allow(reservation).to receive(:locked_inventories).and_return([ first, second ])
      allow(second).to receive(:update!).and_raise(ActiveRecord::RecordNotSaved)

      expect { reservation.cancel! }.to raise_error(ActiveRecord::RecordNotSaved)
      expect(reservation.reload).to be_reserved
      expect(first.reload.remaining_rooms).to eq(0)
    end

    it "チェックアウト日前は宿泊済みにできない" do
      travel_to check_in_date + 1

      expect { reservation.complete! }.to raise_error(Reservation::InvalidStatusError)
      expect(reservation.reload).to be_reserved
    end

    it "チェックアウト日は受付停止後でも宿泊済みにでき、在庫は変わらない" do
      room_type.update!(reservable: false)
      travel_to check_in_date + 2

      reservation.complete!

      expect(reservation.reload).to be_completed
      expect(first.reload.remaining_rooms).to eq(0)
      expect(second.reload.remaining_rooms).to eq(1)
    end

    it "宿泊済みの予約は管理者もキャンセルできない" do
      travel_to check_in_date + 2
      reservation.complete!

      expect { reservation.cancel!(by_admin: true) }.to raise_error(Reservation::InvalidStatusError)
      expect(first.reload.remaining_rooms).to eq(0)
    end

    it "キャンセル済みの予約は宿泊済みに変更できない" do
      reservation.cancel!
      travel_to check_in_date + 2

      expect { reservation.complete! }.to raise_error(Reservation::InvalidStatusError)
      expect(reservation.reload).to be_cancelled
    end

    it "enumの更新メソッドで在庫の返却を迂回できない" do
      expect { reservation.cancelled! }.to raise_error(ActiveRecord::RecordInvalid)
      expect(reservation.reload).to be_reserved
    end
  end

  describe "同時実行" do
    self.use_transactional_tests = false

    let!(:user) { create(:user) }
    let!(:room_type) { create(:room_type, lodging: create(:lodging, visible: true)) }
    let!(:inventory) { create(:room_inventory, room_type:) }

    after do
      Reservation.where(room_type: room_type).delete_all
      room_type.lodging.destroy!
      user.destroy!
    end

    # 別接続の両方がロック待ちになってから解放し、処理の重なりを保証する。
    def run_concurrently(record, &operation)
      workers = []
      pids = Queue.new
      record.with_lock do
        2.times do
          workers << Thread.new do
            Reservation.connection_pool.with_connection do |connection|
              pids << connection.raw_connection.backend_pid
              operation.call
            end
          end
        end
        Timeout.timeout(10) do
          2.times do
            pid = pids.pop
            Reservation.connection_pool.with_connection do |connection|
              Reservation.uncached do
                Thread.pass until connection.select_value("SELECT cardinality(pg_blocking_pids(#{pid})) > 0")
              end
            end
          end
        end
      end
      workers.map(&:value)
    ensure
      workers.each(&:join)
    end

    it "残り1室に対する2件の予約は1件だけ成立する" do
      results = run_concurrently(inventory) do
        booking = Reservation.new(room_type_id: room_type.id, user_id: user.id, check_in_date: Date.tomorrow, night_count: 1, adult_count: 1)
        booking.reserve!
        :reserved
      rescue Reservation::InsufficientInventoryError
        :sold_out
      end

      expect(results).to contain_exactly(:reserved, :sold_out)
      expect(room_type.reservations.count).to eq(1)
      expect(inventory.reload.remaining_rooms).to eq(0)
    end

    it "同じ予約を同時にキャンセルしても在庫は1室だけ戻る" do
      reservation = build(:reservation, room_type:, user:).reserve!

      results = run_concurrently(reservation) do
        Reservation.find(reservation.id).cancel!
      end

      expect(results).to all(be_cancelled)
      expect(reservation.reload).to be_cancelled
      expect(inventory.reload.remaining_rooms).to eq(1)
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
