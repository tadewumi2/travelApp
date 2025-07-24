class CreateAccommodations < ActiveRecord::Migration[7.1]
  def change
    create_table :accommodations do |t|
      t.references :city, null: false, foreign_key: true
      t.string :name
      t.string :accommodation_type
      t.decimal :price_per_night
      t.decimal :rating
      t.decimal :latitude
      t.decimal :longitude
      t.text :amenities
      t.integer :max_guests

      t.timestamps
    end
  end
end
