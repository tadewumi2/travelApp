class Accommodation < ApplicationRecord
  # Associations
  belongs_to :city

  # Validations
  validates :name, presence: true
  validates :accommodation_type, presence: true
  validates :price_per_night, presence: true, numericality: { greater_than: 0 }
  validates :max_guests, presence: true, numericality: { greater_than: 0 }

  # Instance methods
  def amenities_list
    return [] if amenities.blank?
    amenities.split(',').map(&:strip)
  end
end