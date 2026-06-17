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

ActiveRecord::Schema[8.1].define(version: 2026_06_17_020825) do
  create_table "generations", force: :cascade do |t|
    t.integer "completed_variants", default: 0, null: false
    t.datetime "created_at", null: false
    t.text "extra_context"
    t.string "generation_error"
    t.integer "num_slides", default: 7, null: false
    t.integer "num_variants", default: 1, null: false
    t.string "status", default: "pending", null: false
    t.string "tone"
    t.text "topic", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_generations_on_user_id"
  end

  create_table "slideshows", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "curation_status", default: "generated", null: false
    t.text "extra_context"
    t.string "generation_error"
    t.integer "generation_id"
    t.text "generation_tips"
    t.string "hook"
    t.datetime "last_generated_at"
    t.integer "num_slides", default: 7, null: false
    t.json "slides_json", default: [], null: false
    t.string "status", default: "draft", null: false
    t.text "suggested_caption"
    t.string "title"
    t.string "tone"
    t.text "topic"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["generation_id"], name: "index_slideshows_on_generation_id"
    t.index ["user_id"], name: "index_slideshows_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.integer "generations_this_month", default: 0, null: false
    t.date "last_generation_reset"
    t.text "openrouter_api_key"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "generations", "users"
  add_foreign_key "slideshows", "generations"
  add_foreign_key "slideshows", "users"
end
