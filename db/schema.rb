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

ActiveRecord::Schema[8.1].define(version: 2026_01_01_000015) do
  create_schema "extensions"

  # These are extensions that must be enabled in order to support this database
  enable_extension "extensions.pg_stat_statements"
  enable_extension "extensions.pgcrypto"
  enable_extension "extensions.uuid-ossp"
  enable_extension "graphql.pg_graphql"
  enable_extension "pg_catalog.plpgsql"
  enable_extension "vault.supabase_vault"

  create_table "public.activities", force: :cascade do |t|
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.string "kind"
    t.bigint "lead_id", null: false
    t.text "notes"
    t.datetime "scheduled_at"
    t.bigint "seller_id", null: false
    t.string "status"
    t.datetime "updated_at", null: false
    t.index ["lead_id"], name: "index_activities_on_lead_id"
    t.index ["scheduled_at"], name: "index_activities_on_scheduled_at"
    t.index ["seller_id"], name: "index_activities_on_seller_id"
    t.index ["status"], name: "index_activities_on_status"
  end

  create_table "public.companies", force: :cascade do |t|
    t.jsonb "business_hours", default: {}
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.jsonb "settings", default: {}
    t.string "slug"
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_companies_on_slug", unique: true
  end

  create_table "public.distribution_queues", force: :cascade do |t|
    t.boolean "active", default: true
    t.bigint "company_id", null: false
    t.datetime "created_at", null: false
    t.string "name"
    t.integer "priority", default: 0
    t.integer "round_robin_index", default: 0
    t.jsonb "rules", default: {}
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_distribution_queues_on_company_id"
  end

  create_table "public.lead_audits", force: :cascade do |t|
    t.string "action"
    t.datetime "created_at", null: false
    t.text "description"
    t.bigint "lead_id", null: false
    t.jsonb "metadata", default: {}
    t.bigint "seller_id"
    t.index ["created_at"], name: "index_lead_audits_on_created_at"
    t.index ["lead_id"], name: "index_lead_audits_on_lead_id"
  end

  create_table "public.lead_source_integrations", force: :cascade do |t|
    t.boolean "active", default: true
    t.bigint "company_id", null: false
    t.datetime "created_at", null: false
    t.string "external_id"
    t.string "name"
    t.bigint "seller_id"
    t.string "source_type"
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_lead_source_integrations_on_company_id"
  end

  create_table "public.lead_tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "lead_id", null: false
    t.bigint "tag_id", null: false
    t.datetime "updated_at", null: false
    t.index ["lead_id", "tag_id"], name: "index_lead_tags_on_lead_id_and_tag_id", unique: true
    t.index ["lead_id"], name: "index_lead_tags_on_lead_id"
    t.index ["tag_id"], name: "index_lead_tags_on_tag_id"
  end

  create_table "public.leads", force: :cascade do |t|
    t.string "archive_reason"
    t.datetime "archived_at"
    t.bigint "company_id", null: false
    t.datetime "created_at", null: false
    t.string "email"
    t.string "interest_type", default: "indefinido"
    t.boolean "is_favorite", default: false
    t.datetime "last_interaction_at"
    t.jsonb "metadata", default: {}
    t.string "name"
    t.string "phone"
    t.bigint "property_id"
    t.datetime "received_at"
    t.bigint "seller_id"
    t.string "source"
    t.string "stage"
    t.datetime "updated_at", null: false
    t.decimal "value", precision: 15, scale: 2
    t.index ["company_id"], name: "index_leads_on_company_id"
    t.index ["last_interaction_at"], name: "index_leads_on_last_interaction_at"
    t.index ["property_id"], name: "index_leads_on_property_id"
    t.index ["received_at"], name: "index_leads_on_received_at"
    t.index ["seller_id"], name: "index_leads_on_seller_id"
    t.index ["source"], name: "index_leads_on_source"
    t.index ["stage"], name: "index_leads_on_stage"
  end

  create_table "public.lost_reason_configs", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_lost_reason_configs_on_company_id"
  end

  create_table "public.messages", force: :cascade do |t|
    t.text "body"
    t.datetime "created_at", null: false
    t.string "direction"
    t.bigint "lead_id", null: false
    t.bigint "seller_id"
    t.datetime "sent_at"
    t.string "source"
    t.datetime "updated_at", null: false
    t.index ["lead_id"], name: "index_messages_on_lead_id"
  end

  create_table "public.properties", force: :cascade do |t|
    t.decimal "area", precision: 10, scale: 2
    t.string "code"
    t.bigint "company_id", null: false
    t.datetime "created_at", null: false
    t.string "kind"
    t.string "neighborhood"
    t.integer "parking"
    t.decimal "price", precision: 15, scale: 2
    t.integer "rooms"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_properties_on_company_id"
  end

  create_table "public.proposals", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "lead_id", null: false
    t.text "notes"
    t.bigint "seller_id"
    t.string "type_negotiation"
    t.datetime "updated_at", null: false
    t.decimal "value", precision: 15, scale: 2
    t.index ["lead_id"], name: "index_proposals_on_lead_id"
  end

  create_table "public.push_subscriptions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "endpoint"
    t.jsonb "keys", default: {}
    t.bigint "seller_id", null: false
    t.datetime "updated_at", null: false
    t.index ["seller_id"], name: "index_push_subscriptions_on_seller_id"
  end

  create_table "public.queue_sellers", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.bigint "distribution_queue_id", null: false
    t.boolean "next_to_receive", default: false
    t.bigint "seller_id", null: false
    t.datetime "updated_at", null: false
    t.index ["distribution_queue_id"], name: "index_queue_sellers_on_distribution_queue_id"
    t.index ["seller_id"], name: "index_queue_sellers_on_seller_id"
  end

  create_table "public.sellers", force: :cascade do |t|
    t.boolean "active", default: true
    t.bigint "company_id", null: false
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "name"
    t.string "phone"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.string "role"
    t.datetime "updated_at", null: false
    t.string "username"
    t.index ["company_id"], name: "index_sellers_on_company_id"
    t.index ["email"], name: "index_sellers_on_email", unique: true
    t.index ["reset_password_token"], name: "index_sellers_on_reset_password_token", unique: true
    t.index ["username"], name: "index_sellers_on_username", unique: true
  end

  create_table "public.tags", force: :cascade do |t|
    t.string "color"
    t.bigint "company_id", null: false
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_tags_on_company_id"
  end

  add_foreign_key "public.activities", "public.leads"
  add_foreign_key "public.activities", "public.sellers"
  add_foreign_key "public.distribution_queues", "public.companies"
  add_foreign_key "public.lead_audits", "public.leads"
  add_foreign_key "public.lead_source_integrations", "public.companies"
  add_foreign_key "public.lead_tags", "public.leads"
  add_foreign_key "public.lead_tags", "public.tags"
  add_foreign_key "public.leads", "public.companies"
  add_foreign_key "public.leads", "public.properties"
  add_foreign_key "public.leads", "public.sellers"
  add_foreign_key "public.lost_reason_configs", "public.companies"
  add_foreign_key "public.messages", "public.leads"
  add_foreign_key "public.properties", "public.companies"
  add_foreign_key "public.proposals", "public.leads"
  add_foreign_key "public.push_subscriptions", "public.sellers"
  add_foreign_key "public.queue_sellers", "public.distribution_queues"
  add_foreign_key "public.queue_sellers", "public.sellers"
  add_foreign_key "public.sellers", "public.companies"
  add_foreign_key "public.tags", "public.companies"

end
