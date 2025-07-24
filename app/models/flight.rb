class Flight < ApplicationRecord
  # Associations - specify class_name explicitly
  belongs_to :origin_city, class_name: 'City'
  belongs_to :destination_city, class_name: 'City'

  # Validations
  validates :airline, presence: true
  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :departure_time, presence: true
  validates :arrival_time, presence: true
  validates :duration, presence: true, numericality: { greater_than: 0 }
  validates :aircraft_type, presence: true

  # Instance methods
  def route
    "#{origin_city.name} → #{destination_city.name}"
  end

  def duration_formatted
    hours = duration / 60
    minutes = duration % 60
    "#{hours}h #{minutes}m"
  end
end