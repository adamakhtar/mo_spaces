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

ActiveRecord::Schema[8.0].define(version: 2025_09_15_182761) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "space_invitations", force: :cascade do |t|
    t.bigint "inviter_id", null: false
    t.bigint "space_id", null: false
    t.string "email", null: false
    t.string "role", default: "regular", null: false
    t.string "token", null: false
    t.datetime "expires_at"
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_space_invitations_on_email"
    t.index ["inviter_id"], name: "index_space_invitations_on_inviter_id"
    t.index ["space_id"], name: "index_space_invitations_on_space_id"
    t.index ["token"], name: "index_space_invitations_on_token", unique: true
  end

  create_table "space_users", force: :cascade do |t|
    t.bigint "user_id"
    t.bigint "space_id", null: false
    t.integer "role", null: false
    t.datetime "tombstoned_at"
    t.string "email"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email", "space_id"], name: "unique_email_per_space", unique: true, where: "(email IS NOT NULL)"
    t.index ["space_id"], name: "index_space_users_on_space_id"
    t.index ["space_id"], name: "unique_owner_per_space", unique: true, where: "(role = 0)"
    t.index ["user_id", "space_id"], name: "index_space_users_on_user_and_space", unique: true
    t.index ["user_id"], name: "index_space_users_on_user_id"
    t.check_constraint "role <> 100 OR role = 100 AND email IS NOT NULL", name: "tombstoned_requires_email"
    t.check_constraint "role <> 100 OR role = 100 AND tombstoned_at IS NOT NULL", name: "tombstoned_requires_timestamp"
  end

  create_table "spaces", force: :cascade do |t|
    t.string "name", limit: 60, null: false
    t.string "subdomain", limit: 16, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["subdomain"], name: "index_spaces_on_subdomain", unique: true
    t.check_constraint "char_length(subdomain::text) >= 3 AND char_length(subdomain::text) <= 16", name: "subdomain_length_check"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "space_invitations", "spaces"
  add_foreign_key "space_invitations", "users", column: "inviter_id"
  add_foreign_key "space_users", "spaces"
  add_foreign_key "space_users", "users"
end
