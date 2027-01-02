# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2027_01_02_145911) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "lodgings", force: :cascade do |t|
    t.string "name", null: false
    t.string "prefecture", null: false
    t.string "address", null: false
    t.string "phone_number", null: false
    t.string "lodging_type", null: false
    t.text "description", null: false
    t.boolean "visible", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["prefecture", "lodging_type"], name: "index_lodgings_on_prefecture_and_lodging_type"
  end

  create_table "reservations", force: :cascade do |t|
    t.bigint "user_id"
    t.bigint "room_type_id", null: false
    t.date "check_in_date", null: false
    t.integer "night_count", null: false
    t.integer "adult_count", null: false
    t.integer "child_count", default: 0, null: false
    t.bigint "total_price", null: false, comment: "予約確定時の税込合計金額（円）"
    t.string "status", default: "reserved", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["room_type_id"], name: "index_reservations_on_room_type_id"
    t.index ["user_id"], name: "index_reservations_on_user_id"
    t.check_constraint "adult_count > 0 OR child_count > 0"
    t.check_constraint "adult_count >= 0"
    t.check_constraint "child_count >= 0"
    t.check_constraint "night_count >= 1 AND night_count <= 5"
    t.check_constraint "status::text <> 'reserved'::text OR user_id IS NOT NULL"
    t.check_constraint "status::text = ANY (ARRAY['reserved'::character varying, 'completed'::character varying, 'cancelled'::character varying]::text[])"
    t.check_constraint "total_price >= 0"
  end

  create_table "room_inventories", force: :cascade do |t|
    t.bigint "room_type_id", null: false
    t.date "stay_date", null: false
    t.integer "remaining_rooms", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["room_type_id", "stay_date"], name: "index_room_inventories_on_room_type_id_and_stay_date", unique: true
    t.check_constraint "remaining_rooms >= 0"
  end

  create_table "room_types", force: :cascade do |t|
    t.bigint "lodging_id", null: false
    t.string "name", null: false
    t.integer "capacity", null: false
    t.integer "base_price", null: false, comment: "大人1人・1泊あたりの税抜金額（円）"
    t.text "description"
    t.integer "display_order", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "reservable", default: true, null: false
    t.index ["lodging_id", "display_order"], name: "index_room_types_on_lodging_id_and_display_order", unique: true
    t.index ["lodging_id", "name"], name: "index_room_types_on_lodging_id_and_name", unique: true
    t.check_constraint "base_price > 0"
    t.check_constraint "capacity > 0"
    t.check_constraint "display_order > 0"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "encrypted_password", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "reservations", "room_types"
  add_foreign_key "reservations", "users"
  add_foreign_key "room_inventories", "room_types"
  add_foreign_key "room_types", "lodgings"
end
