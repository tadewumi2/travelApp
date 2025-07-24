class CitiesController < ApplicationController
  before_action :set_city, only: [:show, :weather, :map_data]

  def index
    @cities = City.includes(:accommodations, :activities, :departure_flights)

    # Search functionality (Requirement 4.1 - Simple Search)
    if params[:search].present?
      @cities = @cities.where("name ILIKE ? OR country ILIKE ?",
                             "%#{params[:search]}%", "%#{params[:search]}%")
    end

    # Hierarchical filtering (Requirement 4.2 - Hierarchical Search)
    if params[:country].present?
      @cities = @cities.where(country: params[:country])
    end

    if params[:min_budget].present? && params[:max_budget].present?
      # Filter cities by average accommodation price range
      @cities = @cities.joins(:accommodations)
                       .group('cities.id')
                       .having('AVG(accommodations.price_per_night) BETWEEN ? AND ?',
                              params[:min_budget], params[:max_budget])
    end

    # Pagination (Requirement 3.5)
    @cities = @cities.page(params[:page]).per(12)

    # For filter dropdowns
    @countries = City.distinct.pluck(:country).sort
    @total_cities = City.count
  end

  def show
    # Requirement 3.2 - Member Pages with detailed data
    # Requirement 3.3 - Multi-model data on member pages

    @accommodations = @city.accommodations
                           .includes(:city)
                           .order(:price_per_night)
                           .page(params[:accommodation_page])
                           .per(6)

    @activities = @city.activities
                       .includes(:categories)
                       .order(:rating)
                       .page(params[:activity_page])
                       .per(8)

    @flights_from = @city.departure_flights
                         .includes(:destination_city)
                         .order(:price)
                         .limit(5)

    @flights_to = @city.arrival_flights
                       .includes(:origin_city)
                       .order(:price)
                       .limit(5)

    @weather = @city.weather_data
                    .where('date >= ?', Date.current)
                    .order(:date)
                    .limit(7)

    @stats = {
      avg_accommodation_price: @city.accommodations.average(:price_per_night)&.round(2) || 0,
      accommodation_count: @city.accommodations.count,
      activity_count: @city.activities.count,
      avg_activity_price: @city.activities.average(:price)&.round(2) || 0,
      total_flights: @city.departure_flights.count + @city.arrival_flights.count
    }

    # For mapping (Requirement 3.6)
    @map_locations = {
      accommodations: @city.accommodations.where.not(latitude: nil, longitude: nil)
                           .limit(20)
                           .pluck(:name, :latitude, :longitude, :price_per_night),
      activities: @city.activities.where.not(latitude: nil, longitude: nil)
                       .limit(20)
                       .pluck(:name, :latitude, :longitude, :price)
    }
  end

  def weather
    # AJAX endpoint for weather data
    @weather = @city.weather_data
                    .where('date >= ?', Date.current)
                    .order(:date)
                    .limit(14)

    render json: @weather.map { |w|
      {
        date: w.date.strftime('%Y-%m-%d'),
        temp_high: w.temperature_high,
        temp_low: w.temperature_low,
        conditions: w.conditions,
        precipitation: w.precipitation_chance
      }
    }
  end

  def map_data
    # AJAX endpoint for map data (Requirement 3.6)
    locations = []

    # Add accommodations to map
    @city.accommodations.where.not(latitude: nil, longitude: nil).each do |acc|
      locations << {
        type: 'accommodation',
        name: acc.name,
        lat: acc.latitude,
        lng: acc.longitude,
        price: acc.price_per_night,
        rating: acc.rating,
        info: "#{acc.accommodation_type.titleize} - $#{acc.price_per_night}/night"
      }
    end

    # Add activities to map
    @city.activities.where.not(latitude: nil, longitude: nil).each do |activity|
      locations << {
        type: 'activity',
        name: activity.name,
        lat: activity.latitude,
        lng: activity.longitude,
        price: activity.price,
        rating: activity.rating,
        info: activity.is_free? ? 'Free' : "$#{activity.price}"
      }
    end

    render json: {
      center: { lat: @city.latitude, lng: @city.longitude },
      locations: locations
    }
  end

  private

  def set_city
    @city = City.find(params[:id])
  end
end