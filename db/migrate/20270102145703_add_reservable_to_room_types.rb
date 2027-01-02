class AddReservableToRoomTypes < ActiveRecord::Migration[8.1]
  def change
    add_column :room_types, :reservable, :boolean, null: false, default: true
  end
end
