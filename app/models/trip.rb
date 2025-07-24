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

  validate :end_date_after_start_date
  validate :start_date_not_in_past
  validate :different_origin_and_destination

  # Scopes
  scope :upcoming, -> { where('start_date > ?', Date.current) }
  scope :by_budget_range, ->(min, max) { where(budget: min..max) }
  scope :by_destination_country, ->(country) {
    joins(:destination_city).where(cities: { country: country })
  }

  # Instance methods
  def duration_in_days
    (end_date - start_date).to_i + 1
  end

  def cost_per_person
    return 0 if total_cost.nil? || travelers_count.zero?
    total_cost / travelers_count
  end

  def budget_per_person
    budget / travelers_count
  end

  def remaining_budget
    return budget if total_cost.nil?
    budget - total_cost
  end

  def over_budget?
    return false if total_cost.nil?
    total_cost > budget
  end

  def selected_components
    trip_components.where(selected: true)
  end

  def calculate_total_cost!
    # Calculate flight costs
    flight_cost = trip_components.joins(:component)
                                .where(component_type: 'Flight', selected: true)
                                .sum('flights.price') * travelers_count

    # Calculate accommodation costs
    accommodation_cost = trip_components.joins(:component)
                                      .where(component_type: 'Accommodation', selected: true)
                                      .sum('accommodations.price_per_night') * duration_in_days * travelers_count

    # Calculate activity costs
    activity_cost = trip_activities.joins(:activity)
                                  .where(selected: true)
                                  .sum('activities.price') * travelers_count

    self.total_cost = flight_cost + accommodation_cost + activity_cost
    save!
  end

  def budget_usage_percentage
    return 0 if total_cost.nil? || budget.zero?
    [(total_cost / budget * 100), 100].min.round(1)
  end

  def status
    return 'planning' if total_cost.nil? || total_cost.zero?
    return 'over_budget' if over_budget?
    return 'near_budget' if remaining_budget < (budget * 0.1)
    'within_budget'
  end

  def status_color
    case status
    when 'over_budget' then 'danger'
    when 'near_budget' then 'warning'
    when 'within_budget' then 'success'
    else 'secondary'
    end
  end

  private

  def end_date_after_start_date
    return unless start_date && end_date
    errors.add(:end_date, 'must be after start date') if end_date <= start_date
  end

  def start_date_not_in_past
    return unless start_date
    errors.add(:start_date, 'cannot be in the past') if start_date < Date.current
  end

  def different_origin_and_destination
    return unless origin_city && destination_city
    errors.add(:destination_city, 'must be different from origin city') if origin_city == destination_city
  end
end