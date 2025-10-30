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

ActiveRecord::Schema[8.1].define(version: 2025_10_30_154911) do
  create_table "clients", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.decimal "default_amount_for_invoices"
    t.string "email"
    t.string "name"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_clients_on_user_id"
  end

  create_table "invoices", force: :cascade do |t|
    t.decimal "amount"
    t.datetime "created_at", null: false
    t.date "due_date"
    t.string "status"
    t.string "title"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_invoices_on_user_id"
  end

  create_table "telegram_messages", force: :cascade do |t|
    t.bigint "chat_id"
    t.text "content"
    t.datetime "created_at", null: false
    t.string "direction"
    t.bigint "message_id"
    t.string "message_type"
    t.json "metadata"
    t.datetime "sent_at"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["chat_id"], name: "index_telegram_messages_on_chat_id"
    t.index ["message_id"], name: "index_telegram_messages_on_message_id"
    t.index ["user_id", "sent_at"], name: "index_telegram_messages_on_user_id_and_sent_at"
    t.index ["user_id"], name: "index_telegram_messages_on_user_id"
  end

  create_table "telegram_sessions", force: :cascade do |t|
    t.json "context"
    t.datetime "created_at", null: false
    t.datetime "expires_at"
    t.string "state"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["expires_at"], name: "index_telegram_sessions_on_expires_at"
    t.index ["user_id", "state"], name: "index_telegram_sessions_on_user_id_and_state"
    t.index ["user_id"], name: "index_telegram_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "name"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.bigint "telegram_chat_id"
    t.datetime "telegram_connected_at"
    t.datetime "telegram_last_interaction_at"
    t.bigint "telegram_user_id"
    t.string "telegram_username"
    t.string "telegram_verification_token"
    t.datetime "telegram_verified_at"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["telegram_user_id"], name: "index_users_on_telegram_user_id"
    t.index ["telegram_verification_token"], name: "index_users_on_telegram_verification_token"
  end

  add_foreign_key "clients", "users"
  add_foreign_key "invoices", "users"
  add_foreign_key "telegram_messages", "users"
  add_foreign_key "telegram_sessions", "users"
end
