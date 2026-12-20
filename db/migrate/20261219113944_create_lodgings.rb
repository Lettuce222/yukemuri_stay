class CreateLodgings < ActiveRecord::Migration[8.1]
  def change
    create_table :lodgings do |t|
      t.string :name, null: false
      t.string :prefecture, null: false
      t.string :address, null: false
      t.string :phone_number, null: false
      t.string :lodging_type, null: false
      t.text :description, null: false
      t.boolean :visible, null: false, default: false

      t.timestamps

      t.index [ :prefecture, :lodging_type ]
    end
  end
end
