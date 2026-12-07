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

ActiveRecord::Schema[7.0].define(version: 2026_12_07_172623) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "active_storage_attachments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.uuid "record_id", null: false
    t.uuid "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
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

  create_table "active_storage_variant_records", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "customers", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name"
    t.string "phone"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "phone_code"
    t.string "notes"
    t.string "address"
    t.index ["name"], name: "index_customers_on_name"
    t.index ["phone"], name: "index_customers_on_phone"
  end

  create_table "expenses", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "trip_id", null: false
    t.string "title", null: false
    t.decimal "amount", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["trip_id"], name: "index_expenses_on_trip_id"
  end

  create_table "package_insurance_plans", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.decimal "cost"
    t.decimal "coverage"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "packages", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "shipment_id", null: false
    t.string "name", null: false
    t.decimal "price", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "status", default: 0
    t.uuid "product_id"
    t.string "tracking_number"
    t.string "carrier"
    t.string "declaration"
    t.string "public_notes"
    t.uuid "package_insurance_plan_id"
    t.decimal "insurance_cost", default: "0.0"
    t.decimal "insurance_coverage", default: "0.0"
    t.decimal "zone_fee", default: "0.0"
    t.decimal "weight_lb"
    t.decimal "overweight_fee", default: "0.0"
    t.index ["package_insurance_plan_id"], name: "index_packages_on_package_insurance_plan_id"
    t.index ["product_id"], name: "index_packages_on_product_id"
    t.index ["shipment_id"], name: "index_packages_on_shipment_id"
  end

  create_table "payments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "shipment_id", null: false
    t.decimal "amount", null: false
    t.integer "payment_method", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["payment_method"], name: "index_payments_on_payment_method"
    t.index ["shipment_id"], name: "index_payments_on_shipment_id"
  end

  create_table "products", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.decimal "price", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_products_on_name"
  end

  create_table "recipients", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.string "phone"
    t.string "city", null: false
    t.string "state", null: false
    t.string "zip_code"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "delivery_type", null: false
    t.string "pickup_location"
    t.string "home_address"
    t.index ["name"], name: "index_recipients_on_name"
    t.index ["phone"], name: "index_recipients_on_phone"
    t.index ["zip_code"], name: "index_recipients_on_zip_code"
  end

  create_table "shipments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "trip_id", null: false
    t.uuid "recipient_id"
    t.uuid "customer_id"
    t.uuid "user_id", null: false
    t.integer "shipment_number"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "status", default: 0
    t.string "customer_name"
    t.string "customer_phone"
    t.string "customer_phone_code"
    t.string "recipient_name"
    t.string "recipient_phone"
    t.string "recipient_city"
    t.string "recipient_state"
    t.string "recipient_zip_code"
    t.integer "recipient_delivery_type"
    t.string "recipient_home_address"
    t.string "recipient_pickup_location"
    t.datetime "registered_at"
    t.string "customer_notes"
    t.string "customer_address"
    t.date "next_trip_date"
    t.index ["customer_id"], name: "index_shipments_on_customer_id"
    t.index ["recipient_id"], name: "index_shipments_on_recipient_id"
    t.index ["shipment_number"], name: "index_shipments_on_shipment_number"
    t.index ["trip_id"], name: "index_shipments_on_trip_id"
    t.index ["user_id"], name: "index_shipments_on_user_id"
  end

  create_table "tenant_invoice_items", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "description"
    t.integer "amount_cents"
    t.uuid "tenant_invoice_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["tenant_invoice_id"], name: "index_tenant_invoice_items_on_tenant_invoice_id"
  end

  create_table "tenant_invoices", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "invoice_suite_id", null: false
    t.integer "status"
    t.date "due_date"
    t.integer "total_cents"
    t.string "stripe_invoice_id"
    t.string "hosted_invoice_url"
    t.string "invoice_pdf"
    t.datetime "paid_at"
    t.datetime "voided_at"
    t.string "description"
    t.string "invoice_number"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["invoice_number"], name: "index_tenant_invoices_on_invoice_number"
    t.index ["invoice_suite_id"], name: "index_tenant_invoices_on_invoice_suite_id"
    t.index ["status"], name: "index_tenant_invoices_on_status"
    t.index ["stripe_invoice_id"], name: "index_tenant_invoices_on_stripe_invoice_id"
  end

  create_table "tenant_systems", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.integer "status", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "zone_fee", default: "0.0"
    t.decimal "overweight_limit_lb"
    t.decimal "overweight_fee_per_lb"
  end

  create_table "trips", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.date "date", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["date"], name: "index_trips_on_date"
  end

  create_table "user_permissions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "name"], name: "index_user_permissions_on_user_id_and_name"
    t.index ["user_id"], name: "index_user_permissions_on_user_id"
  end

  create_table "users", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "role", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_role"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "expenses", "trips"
  add_foreign_key "packages", "package_insurance_plans"
  add_foreign_key "packages", "products"
  add_foreign_key "packages", "shipments"
  add_foreign_key "payments", "shipments"
  add_foreign_key "shipments", "customers"
  add_foreign_key "shipments", "recipients"
  add_foreign_key "shipments", "trips"
  add_foreign_key "shipments", "users"
  add_foreign_key "tenant_invoice_items", "tenant_invoices"
  add_foreign_key "user_permissions", "users"
end
