class CreateActivities < ActiveRecord::Migration[7.1]
  def change
    create_table :activities do |t|
      t.references :city, null: false, foreign_key: true
      t.string :name
      t.decimal :price
      t.decimal :rating
      t.decimal :latitude
      t.decimal :longitude
      t.integer :duration
      t.text :description

      t.timestamps
    end
  end
end
