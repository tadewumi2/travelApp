class Activity < ApplicationRecord
  # Associations
  belongs_to :city

  # Validations
  validates :name, presence: true
  validates :price, presence: true, numericality: { greater_than_or_equal_to: 0 }

  # Instance methods
  def is_free?
    price.zero?
  end
end