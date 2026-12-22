class CreateRoomInventories < ActiveRecord::Migration[8.1]
  def change
    create_table :room_inventories do |t|
      t.references :room_type, null: false, foreign_key: true, index: false
      t.date :stay_date, null: false
      t.integer :remaining_rooms, null: false

      t.timestamps

      t.index [ :room_type_id, :stay_date ], unique: true
      t.check_constraint "remaining_rooms >= 0"
    end
  end
end
