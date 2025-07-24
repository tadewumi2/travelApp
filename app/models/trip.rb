class Trip < ApplicationRecord
  # Associations
  belongs_to :origin_city, class_name: 'City'
  belongs_to :destination_city, class_name: 'City'

  has_many :trip_components, dependent: :destroy
  has_many :trip_activities, dependent: :destroy

  # Through associations
  has_many :flights, through: :trip_components, source: :component, source_type: 'Flight'
  has_many :accommodations, through: :trip_components, source: :component, source_type: 'Accommodation'
  has_many :activities, through: :trip_activities

  # Validations
  validates :start_date, presence: true
  validates :end_date, presence: true
  validates :budget, presence: true, numericality: { greater_than: 0 }
  validates :travelers_count, presence: true, numericality: { greater_than: 0, less_than: 20 }
  validates :total_cost, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  # Instance methods
  def duration_in_days
    (end_date - start_date).to_i + 1
  end

  def cost_per_person
    return 0 if total_cost.nil? || travelers_count.zero?
    total_cost / travelers_count
  end

  def remaining_budget
    return budget if total_cost.nil?
    budget - total_cost
  end

  def over_budget?
    return false if total_cost.nil?
    total_cost > budget
  end

  def calculate_total_cost!
    # Simple calculation for now
    self.total_cost = budget * 0.8 # Placeholder
    save!
  end
end