class CreateFlights < ActiveRecord::Migration[7.0]
  def change
    create_table :flights do |t|
      t.references :origin_city, null: false, foreign_key: { to_table: :cities }
      t.references :destination_city, null: false, foreign_key: { to_table: :cities }
      t.string :airline, null: false
      t.decimal :price, precision: 10, scale: 2, null: false
      t.datetime :departure_time, null: false
      t.datetime :arrival_time, null: false
      t.integer :duration, null: false
      t.string :aircraft_type

      t.timestamps
    end

    add_index :flights, [:origin_city_id, :destination_city_id]
    add_index :flights, :departure_time
    add_index :flights, :price
    add_index :flights, :airline
  end
end