class City < ApplicationRecord
  # Associations
  has_many :accommodations, dependent: :destroy
  has_many :activities, dependent: :destroy
  has_many :weather_data, dependent: :destroy

  # Flight associations
  has_many :departure_flights, class_name: 'Flight', foreign_key: 'origin_city_id'
  has_many :arrival_flights, class_name: 'Flight', foreign_key: 'destination_city_id'

  # Trip associations
  has_many :origin_trips, class_name: 'Trip', foreign_key: 'origin_city_id'
  has_many :destination_trips, class_name: 'Trip', foreign_key: 'destination_city_id'

  # Validations
  validates :name, presence: true, length: { minimum: 2, maximum: 100 }
  validates :country, presence: true, length: { minimum: 2, maximum: 100 }
  validates :latitude, presence: true, numericality: { in: -90..90 }
  validates :longitude, presence: true, numericality: { in: -180..180 }
  validates :currency_code, presence: true, length: { is: 3 }
  validates :timezone, presence: true

  # Scopes
  scope :by_country, ->(country) { where(country: country) }

  # Instance methods
  def full_name
    "#{name}, #{country}"
  end

  def average_accommodation_price
    accommodations.average(:price_per_night) || 0
  end
end