class TripsController < ApplicationController
  before_action :set_trip, only: [:show, :edit, :update, :destroy, :update_selections, :optimize_cost]
  before_action :set_cities, only: [:new, :create, :edit, :update]

  def index
    @trips = Trip.includes(:origin_city, :destination_city)
                 .order(created_at: :desc)

    # Hierarchical search by destination country (Requirement 4.2)
    if params[:country].present?
      @trips = @trips.joins(:destination_city)
                    .where(cities: { country: params[:country] })
    end

    # Filter by budget range
    if params[:budget_min].present? && params[:budget_max].present?
      @trips = @trips.where(budget: params[:budget_min]..params[:budget_max])
    end

    # Filter by travel date
    if params[:travel_month].present?
      month, year = params[:travel_month].split('-')
      @trips = @trips.where(
        start_date: Date.new(year.to_i, month.to_i, 1)..Date.new(year.to_i, month.to_i, -1)
      )
    end

    # Pagination (Requirement 3.5)
    @trips = @trips.page(params[:page]).per(10)

    # For filters
    @countries = City.joins(:destination_trips).distinct.pluck(:country).sort
    @total_trips = Trip.count
  end

  def show
    # Requirement 3.2 & 3.3 - Member pages with multi-model data
    @flight_options = @trip.trip_components.includes(:component)
                           .where(component_type: 'Flight')
                           .order('flights.price')

    @accommodation_options = @trip.trip_components.includes(:component)
                                  .where(component_type: 'Accommodation')
                                  .order('accommodations.price_per_night')

    @selected_activities = @trip.trip_activities.where(selected: true)
                                .includes(activity: :categories)

    @available_activities = @trip.destination_city.activities
                                 .includes(:categories)
                                 .limit(12)

    @weather_forecast = @trip.destination_city.weather_data
                             .where(date: @trip.start_date..@trip.end_date)
                             .order(:date)

    # Cost breakdown
    @cost_breakdown = calculate_cost_breakdown
  end

  def new
    @trip = Trip.new

    # Pre-populate from search params
    if params[:origin_city_id].present?
      @trip.origin_city_id = params[:origin_city_id]
    end
    if params[:destination_city_id].present?
      @trip.destination_city_id = params[:destination_city_id]
    end
    if params[:start_date].present?
      @trip.start_date = Date.parse(params[:start_date]) rescue nil
    end
    if params[:travelers].present?
      @trip.travelers_count = params[:travelers]
    end
  end

  def create
    @trip = Trip.new(trip_params)

    if @trip.save
      # Find and add flight options
      flights = Flight.where(
        origin_city: @trip.origin_city,
        destination_city: @trip.destination_city
      ).limit(5)

      flights.each_with_index do |flight, index|
        @trip.trip_components.create!(
          component: flight,
          selected: index == 0
        )
      end

      # Find and add accommodation options
      accommodations = @trip.destination_city.accommodations
                            .where('max_guests >= ?', @trip.travelers_count)
                            .limit(5)

      accommodations.each_with_index do |accommodation, index|
        @trip.trip_components.create!(
          component: accommodation,
          selected: index == 0
        )
      end

      # Add popular activities
      activities = @trip.destination_city.activities.limit(10)
      activities.each do |activity|
        @trip.trip_activities.create!(
          activity: activity,
          selected: false
        )
      end

      @trip.calculate_total_cost!
      redirect_to @trip, notice: 'Trip was successfully created! Adjust your selections below.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @trip.update(trip_params)
      @trip.calculate_total_cost!
      redirect_to @trip, notice: 'Trip was successfully updated!'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @trip.destroy
    redirect_to trips_url, notice: 'Trip was successfully deleted.'
  end

  def update_selections
    # AJAX endpoint for updating trip component selections
    if params[:component_type] == 'flight'
      @trip.trip_components.where(component_type: 'Flight').update_all(selected: false)
      component = @trip.trip_components.find(params[:component_id])
      component.update(selected: true)
    elsif params[:component_type] == 'accommodation'
      @trip.trip_components.where(component_type: 'Accommodation').update_all(selected: false)
      component = @trip.trip_components.find(params[:component_id])
      component.update(selected: true)
    elsif params[:component_type] == 'activity'
      activity = @trip.trip_activities.find(params[:activity_id])
      activity.update(selected: !activity.selected)
    end

    @trip.calculate_total_cost!

    render json: {
      total_cost: @trip.total_cost,
      remaining_budget: @trip.remaining_budget,
      over_budget: @trip.over_budget?,
      cost_breakdown: calculate_cost_breakdown
    }
  end

  def optimize_cost
    # Smart cost optimization feature
    # Find cheapest flight
    cheapest_flight = @trip.trip_components.joins(:component)
                           .where(component_type: 'Flight')
                           .order('flights.price')
                           .first

    # Find cheapest accommodation that fits travelers
    cheapest_accommodation = @trip.trip_components.joins(:component)
                                  .where(component_type: 'Accommodation')
                                  .where('accommodations.max_guests >= ?', @trip.travelers_count)
                                  .order('accommodations.price_per_night')
                                  .first

    # Update selections
    @trip.trip_components.where(component_type: 'Flight').update_all(selected: false)
    @trip.trip_components.where(component_type: 'Accommodation').update_all(selected: false)

    cheapest_flight&.update(selected: true)
    cheapest_accommodation&.update(selected: true)

    # Select only free activities
    @trip.trip_activities.joins(:activity).update_all(selected: false)
    @trip.trip_activities.joins(:activity).where('activities.price = 0').update_all(selected: true)

    @trip.calculate_total_cost!

    redirect_to @trip, notice: 'Trip optimized for lowest cost!'
  end

  private

  def set_trip
    @trip = Trip.find(params[:id])
  end

  def set_cities
    @cities = City.order(:name)
  end

  def trip_params
    params.require(:trip).permit(:origin_city_id, :destination_city_id,
                                 :start_date, :end_date, :budget, :travelers_count)
  end

  def calculate_cost_breakdown
    selected_flights = @trip.trip_components.includes(:component)
                            .where(component_type: 'Flight', selected: true)

    selected_accommodations = @trip.trip_components.includes(:component)
                                   .where(component_type: 'Accommodation', selected: true)

    selected_activities = @trip.trip_activities.where(selected: true)
                               .includes(:activity)

    flight_cost = selected_flights.sum { |tc| tc.component.price * @trip.travelers_count }

    accommodation_cost = selected_accommodations.sum do |tc|
      tc.component.price_per_night * @trip.duration_in_days * @trip.travelers_count
    end

    activity_cost = selected_activities.sum { |ta| ta.activity.price * @trip.travelers_count }

    {
      flights: flight_cost,
      accommodations: accommodation_cost,
      activities: activity_cost,
      total: flight_cost + accommodation_cost + activity_cost
    }
  end
end