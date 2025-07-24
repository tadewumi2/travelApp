class CreateCities < ActiveRecord::Migration[7.1]
  def change
    create_table :cities do |t|
      t.string :name
      t.string :country
      t.decimal :latitude
      t.decimal :longitude
      t.string :currency_code
      t.string :timezone

      t.timestamps
    end
  end
end
