class CreateTrips < ActiveRecord::Migration[7.0]
  def change
    create_table :trips do |t|
      t.references :origin_city, null: false, foreign_key: { to_table: :cities }
      t.references :destination_city, null: false, foreign_key: { to_table: :cities }
      t.date :start_date, null: false
      t.date :end_date, null: false
      t.decimal :budget, precision: 10, scale: 2, null: false
      t.integer :travelers_count, null: false
      t.decimal :total_cost, precision: 10, scale: 2

      t.timestamps
    end

    add_index :trips, :start_date
    add_index :trips, [:origin_city_id, :destination_city_id]
    add_index :trips, :budget
  end
end