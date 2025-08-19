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

ActiveRecord::Schema[8.0].define(version: 2025_06_03_090342) do
  create_table "battles", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "character_id", null: false
    t.bigint "pnj_id", null: false
    t.boolean "character_won", default: false
    t.boolean "is_finished", default: false
    t.integer "character_remaining_health"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "status", default: "in_progress", null: false
    t.string "mode", default: "manual", null: false
    t.integer "turn_count", default: 0, null: false
    t.integer "character_special_attack_cooldown", default: 0, null: false
    t.integer "pnj_special_attack_cooldown", default: 0, null: false
    t.boolean "character_defending", default: false, null: false
    t.boolean "pnj_defending", default: false, null: false
    t.integer "pnj_remaining_health"
    t.string "character_action"
    t.string "pnj_action"
    t.text "battle_log"
    t.index ["character_id"], name: "index_battles_on_character_id"
    t.index ["pnj_id"], name: "index_battles_on_pnj_id"
  end

  create_table "character_quests", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "character_id", null: false
    t.bigint "quest_id", null: false
    t.integer "current_step", default: 1
    t.boolean "completed", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "status", default: "in_progress"
    t.boolean "battle_completed", default: false, null: false
    t.index ["character_id", "quest_id"], name: "index_character_quests_on_character_id_and_quest_id", unique: true
    t.index ["character_id"], name: "index_character_quests_on_character_id"
    t.index ["quest_id"], name: "index_character_quests_on_quest_id"
    t.index ["status"], name: "index_character_quests_on_status"
  end

  create_table "characters", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "name", null: false
    t.integer "level", default: 1
    t.integer "experience", default: 0
    t.integer "health", default: 10
    t.integer "strength", default: 10
    t.string "avatar"
    t.integer "available_points", default: 10
    t.integer "money", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "class_type"
    t.integer "next_level_exp", default: 100
    t.integer "defense", default: 5, null: false
    t.integer "speed", default: 8, null: false
    t.integer "super_attack_power", default: 15, null: false
    t.text "special_abilities"
    t.index ["user_id"], name: "index_characters_on_user_id"
  end

  create_table "group_members", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "group_id", null: false
    t.bigint "character_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["character_id"], name: "index_group_members_on_character_id"
    t.index ["group_id", "character_id"], name: "index_group_members_on_group_id_and_character_id", unique: true
    t.index ["group_id"], name: "index_group_members_on_group_id"
  end

  create_table "groups", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "name", null: false
    t.bigint "leader_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["leader_id"], name: "index_groups_on_leader_id"
  end

  create_table "inventories", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "character_id", null: false
    t.bigint "head_item_id"
    t.bigint "weapon_item_id"
    t.bigint "shield_item_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["character_id"], name: "index_inventories_on_character_id"
    t.index ["head_item_id"], name: "index_inventories_on_head_item_id"
    t.index ["shield_item_id"], name: "index_inventories_on_shield_item_id"
    t.index ["weapon_item_id"], name: "index_inventories_on_weapon_item_id"
  end

  create_table "inventory_items", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "inventory_id", null: false
    t.bigint "item_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["inventory_id"], name: "index_inventory_items_on_inventory_id"
    t.index ["item_id"], name: "index_inventory_items_on_item_id"
  end

  create_table "items", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.string "image"
    t.integer "health_bonus", default: 0
    t.integer "strength_bonus", default: 0
    t.integer "experience_bonus", default: 0
    t.integer "price", default: 0
    t.string "item_type", null: false
    t.boolean "for_sale", default: false
    t.bigint "owner_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "defense_bonus", default: 0, null: false
    t.integer "speed_bonus", default: 0, null: false
    t.integer "super_attack_bonus", default: 0, null: false
    t.integer "critical_chance_bonus", default: 0, null: false
    t.integer "resistance_bonus", default: 0, null: false
    t.index ["owner_id"], name: "index_items_on_owner_id"
  end

  create_table "level_requirements", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.integer "level", null: false
    t.integer "experience_required", null: false
    t.integer "health_bonus", default: 0
    t.integer "strength_bonus", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["level"], name: "index_level_requirements_on_level", unique: true
  end

  create_table "marketplace_items", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "item_id", null: false
    t.bigint "seller_id", null: false
    t.bigint "buyer_id"
    t.integer "price", null: false
    t.string "status", default: "for_sale", null: false
    t.text "description"
    t.datetime "sold_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["buyer_id"], name: "index_marketplace_items_on_buyer_id"
    t.index ["item_id"], name: "index_marketplace_items_on_item_id"
    t.index ["price"], name: "index_marketplace_items_on_price"
    t.index ["seller_id", "status"], name: "index_marketplace_items_on_seller_id_and_status"
    t.index ["seller_id"], name: "index_marketplace_items_on_seller_id"
    t.index ["status"], name: "index_marketplace_items_on_status"
  end

  create_table "messages", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "sender_id", null: false
    t.bigint "npc_id"
    t.text "content", null: false
    t.boolean "is_from_npc", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["npc_id"], name: "index_messages_on_npc_id"
    t.index ["sender_id"], name: "index_messages_on_sender_id"
  end

  create_table "pnjs", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.string "avatar"
    t.integer "health", null: false
    t.integer "strength", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "level", default: 1
    t.string "model_path"
    t.string "special_attack"
    t.text "special_attack_description"
    t.integer "defense", default: 5, null: false
    t.integer "speed", default: 8, null: false
    t.integer "super_attack_power", default: 15, null: false
  end

  create_table "quest_rewards", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "quest_id", null: false
    t.bigint "item_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "experience_points", default: 0
    t.integer "money_reward", default: 0, null: false
    t.index ["item_id"], name: "index_quest_rewards_on_item_id"
    t.index ["money_reward"], name: "index_quest_rewards_on_money_reward"
    t.index ["quest_id"], name: "index_quest_rewards_on_quest_id"
  end

  create_table "quest_steps", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "quest_id", null: false
    t.text "description"
    t.integer "step_number", null: false
    t.integer "experience_reward", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "step_type", default: "normal"
    t.bigint "pnj_id"
    t.bigint "riddle_id"
    t.index ["pnj_id"], name: "index_quest_steps_on_pnj_id"
    t.index ["quest_id", "step_number"], name: "index_quest_steps_on_quest_id_and_step_number", unique: true
    t.index ["quest_id"], name: "index_quest_steps_on_quest_id"
    t.index ["riddle_id"], name: "index_quest_steps_on_riddle_id"
    t.index ["step_type"], name: "index_quest_steps_on_step_type"
  end

  create_table "quests", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "title", null: false
    t.text "description"
    t.integer "experience_reward", default: 0
    t.bigint "creator_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "level_requirement", default: 1
    t.boolean "is_repeatable", default: false
    t.index ["creator_id"], name: "index_quests_on_creator_id"
  end

  create_table "riddles", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "quest_step_id", null: false
    t.text "question", null: false
    t.text "correct_answer", null: false
    t.text "wrong_answer_1"
    t.text "wrong_answer_2"
    t.text "wrong_answer_3"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["quest_step_id"], name: "index_riddles_on_quest_step_id"
  end

  create_table "users", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "username", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.boolean "is_game_master", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["username"], name: "index_users_on_username", unique: true
  end

  add_foreign_key "battles", "characters"
  add_foreign_key "battles", "pnjs"
  add_foreign_key "character_quests", "characters"
  add_foreign_key "character_quests", "quests"
  add_foreign_key "characters", "users"
  add_foreign_key "group_members", "characters"
  add_foreign_key "group_members", "groups"
  add_foreign_key "groups", "characters", column: "leader_id"
  add_foreign_key "inventories", "characters"
  add_foreign_key "inventories", "items", column: "head_item_id"
  add_foreign_key "inventories", "items", column: "shield_item_id"
  add_foreign_key "inventories", "items", column: "weapon_item_id"
  add_foreign_key "inventory_items", "inventories"
  add_foreign_key "inventory_items", "items"
  add_foreign_key "items", "users", column: "owner_id"
  add_foreign_key "marketplace_items", "characters", column: "buyer_id"
  add_foreign_key "marketplace_items", "characters", column: "seller_id"
  add_foreign_key "marketplace_items", "items"
  add_foreign_key "messages", "pnjs", column: "npc_id"
  add_foreign_key "messages", "users", column: "sender_id"
  add_foreign_key "quest_rewards", "items"
  add_foreign_key "quest_rewards", "quests"
  add_foreign_key "quest_steps", "quests"
  add_foreign_key "quests", "users", column: "creator_id"
  add_foreign_key "riddles", "quest_steps"
end
