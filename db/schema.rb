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

ActiveRecord::Schema[8.0].define(version: 2025_05_23_050639) do
  create_table "growth_events", force: :cascade do |t|
    t.string "title", null: false
    t.text "description"
    t.date "date", null: false
    t.string "privacy_level", default: "private", null: false
    t.integer "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "date"], name: "index_growth_events_on_user_id_and_date"
    t.index ["user_id"], name: "index_growth_events_on_user_id"
  end

  create_table "growth_events_tags", id: false, force: :cascade do |t|
    t.integer "growth_event_id", null: false
    t.integer "tag_id", null: false
    t.index ["growth_event_id", "tag_id"], name: "index_growth_events_tags_on_growth_event_id_and_tag_id", unique: true
    t.index ["tag_id", "growth_event_id"], name: "index_growth_events_tags_on_tag_id_and_growth_event_id"
  end

  create_table "knowledge_node_connections", force: :cascade do |t|
    t.integer "knowledge_node_id", null: false
    t.integer "connected_node_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["connected_node_id"], name: "index_knowledge_node_connections_on_connected_node_id"
    t.index ["knowledge_node_id", "connected_node_id"], name: "idx_knowledge_connections_unique", unique: true
    t.index ["knowledge_node_id"], name: "index_knowledge_node_connections_on_knowledge_node_id"
  end

  create_table "knowledge_nodes", force: :cascade do |t|
    t.string "title", null: false
    t.text "description"
    t.integer "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["title"], name: "index_knowledge_nodes_on_title"
    t.index ["user_id"], name: "index_knowledge_nodes_on_user_id"
  end

  create_table "knowledge_nodes_tags", id: false, force: :cascade do |t|
    t.integer "knowledge_node_id", null: false
    t.integer "tag_id", null: false
    t.index ["knowledge_node_id", "tag_id"], name: "index_knowledge_nodes_tags_on_knowledge_node_id_and_tag_id", unique: true
    t.index ["tag_id", "knowledge_node_id"], name: "index_knowledge_nodes_tags_on_tag_id_and_knowledge_node_id"
  end

  create_table "tags", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_tags_on_name", unique: true
  end

  create_table "user_skills", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "knowledge_node_id", null: false
    t.integer "level", null: false
    t.float "spike_rating", default: 0.0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["knowledge_node_id"], name: "index_user_skills_on_knowledge_node_id"
    t.index ["user_id", "knowledge_node_id"], name: "index_user_skills_on_user_id_and_knowledge_node_id", unique: true
    t.index ["user_id"], name: "index_user_skills_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "role", default: "member", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "password_digest"
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "growth_events", "users"
  add_foreign_key "knowledge_node_connections", "knowledge_nodes"
  add_foreign_key "knowledge_nodes", "users"
  add_foreign_key "user_skills", "knowledge_nodes"
  add_foreign_key "user_skills", "users"
end
