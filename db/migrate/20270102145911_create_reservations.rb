class CreateReservations < ActiveRecord::Migration[8.1]
  def change
    create_table :reservations do |t|
      t.references :user, foreign_key: true
      t.references :room_type, null: false, foreign_key: true
      t.date :check_in_date, null: false
      t.integer :night_count, null: false
      t.integer :adult_count, null: false
      t.integer :child_count, null: false, default: 0
      t.bigint :total_price, null: false, comment: "予約確定時の税込合計金額（円）"
      t.string :status, null: false, default: "reserved"

      t.timestamps

      t.check_constraint "night_count BETWEEN 1 AND 5"
      t.check_constraint "adult_count >= 0"
      t.check_constraint "child_count >= 0"
      t.check_constraint "adult_count > 0 OR child_count > 0"
      t.check_constraint "total_price >= 0"
      t.check_constraint "status IN ('reserved', 'completed', 'cancelled')"
      t.check_constraint "status <> 'reserved' OR user_id IS NOT NULL"
    end
  end
end
