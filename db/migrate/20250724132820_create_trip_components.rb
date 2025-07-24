class CreateTripComponents < ActiveRecord::Migration[7.1]
  def change
    create_table :trip_components do |t|
      t.references :trip, null: false, foreign_key: true
      t.references :component, polymorphic: true, null: false
      t.boolean :selected
      t.date :booking_date

      t.timestamps
    end
  end
end
