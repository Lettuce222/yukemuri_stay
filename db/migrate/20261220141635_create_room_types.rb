class CreateRoomTypes < ActiveRecord::Migration[8.1]
  def change
    create_table :room_types do |t|
      t.references :lodging, null: false, foreign_key: true, index: false
      t.string :name, null: false
      t.integer :capacity, null: false
      t.integer :base_price, null: false, comment: "大人1人・1泊あたりの税抜金額（円）"
      t.text :description
      t.integer :display_order, null: false

      t.timestamps

      t.index [ :lodging_id, :name ], unique: true
      t.index [ :lodging_id, :display_order ], unique: true

      t.check_constraint "capacity > 0"
      t.check_constraint "base_price > 0"
      t.check_constraint "display_order > 0"
    end
  end
end
