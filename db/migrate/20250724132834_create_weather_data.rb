class CreateWeatherData < ActiveRecord::Migration[7.1]
  def change
    create_table :weather_data do |t|
      t.references :city, null: false, foreign_key: true
      t.date :date
      t.decimal :temperature_high
      t.decimal :temperature_low
      t.string :conditions
      t.integer :precipitation_chance

      t.timestamps
    end
  end
end
