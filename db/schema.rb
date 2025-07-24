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

ActiveRecord::Schema[7.1].define(version: 2025_07_24_132834) do
  create_table "accommodations", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "city_id", null: false
    t.string "name"
    t.string "accommodation_type"
    t.decimal "price_per_night", precision: 10
    t.decimal "rating", precision: 10
    t.decimal "latitude", precision: 10
    t.decimal "longitude", precision: 10
    t.text "amenities"
    t.integer "max_guests"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["city_id"], name: "index_accommodations_on_city_id"
  end

  create_table "activities", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "city_id", null: false
    t.string "name"
    t.decimal "price", precision: 10
    t.decimal "rating", precision: 10
    t.decimal "latitude", precision: 10
    t.decimal "longitude", precision: 10
    t.integer "duration"
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["city_id"], name: "index_activities_on_city_id"
  end

  create_table "activity_categories", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "activity_id", null: false
    t.bigint "category_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["activity_id"], name: "index_activity_categories_on_activity_id"
    t.index ["category_id"], name: "index_activity_categories_on_category_id"
  end

  create_table "categories", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "name"
    t.text "description"
    t.string "icon"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "cities", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "name"
    t.string "country"
    t.decimal "latitude", precision: 10
    t.decimal "longitude", precision: 10
    t.string "currency_code"
    t.string "timezone"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "flights", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "origin_city_id", null: false
    t.bigint "destination_city_id", null: false
    t.string "airline", null: false
    t.decimal "price", precision: 10, scale: 2, null: false
    t.datetime "departure_time", null: false
    t.datetime "arrival_time", null: false
    t.integer "duration", null: false
    t.string "aircraft_type"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["airline"], name: "index_flights_on_airline"
    t.index ["departure_time"], name: "index_flights_on_departure_time"
    t.index ["destination_city_id"], name: "index_flights_on_destination_city_id"
    t.index ["origin_city_id", "destination_city_id"], name: "index_flights_on_origin_city_id_and_destination_city_id"
    t.index ["origin_city_id"], name: "index_flights_on_origin_city_id"
    t.index ["price"], name: "index_flights_on_price"
  end

  create_table "trip_activities", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "trip_id", null: false
    t.bigint "activity_id", null: false
    t.boolean "selected"
    t.date "booking_date"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["activity_id"], name: "index_trip_activities_on_activity_id"
    t.index ["trip_id"], name: "index_trip_activities_on_trip_id"
  end

  create_table "trip_components", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "trip_id", null: false
    t.string "component_type", null: false
    t.bigint "component_id", null: false
    t.boolean "selected"
    t.date "booking_date"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["component_type", "component_id"], name: "index_trip_components_on_component"
    t.index ["trip_id"], name: "index_trip_components_on_trip_id"
  end

  create_table "trips", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "origin_city_id", null: false
    t.bigint "destination_city_id", null: false
    t.date "start_date", null: false
    t.date "end_date", null: false
    t.decimal "budget", precision: 10, scale: 2, null: false
    t.integer "travelers_count", null: false
    t.decimal "total_cost", precision: 10, scale: 2
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["budget"], name: "index_trips_on_budget"
    t.index ["destination_city_id"], name: "index_trips_on_destination_city_id"
    t.index ["origin_city_id", "destination_city_id"], name: "index_trips_on_origin_city_id_and_destination_city_id"
    t.index ["origin_city_id"], name: "index_trips_on_origin_city_id"
    t.index ["start_date"], name: "index_trips_on_start_date"
  end

  create_table "weather_data", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.bigint "city_id", null: false
    t.date "date"
    t.decimal "temperature_high", precision: 10
    t.decimal "temperature_low", precision: 10
    t.string "conditions"
    t.integer "precipitation_chance"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["city_id"], name: "index_weather_data_on_city_id"
  end

  add_foreign_key "accommodations", "cities"
  add_foreign_key "activities", "cities"
  add_foreign_key "activity_categories", "activities"
  add_foreign_key "activity_categories", "categories"
  add_foreign_key "flights", "cities", column: "destination_city_id"
  add_foreign_key "flights", "cities", column: "origin_city_id"
  add_foreign_key "trip_activities", "activities"
  add_foreign_key "trip_activities", "trips"
  add_foreign_key "trip_components", "trips"
  add_foreign_key "trips", "cities", column: "destination_city_id"
  add_foreign_key "trips", "cities", column: "origin_city_id"
  add_foreign_key "weather_data", "cities"
end
