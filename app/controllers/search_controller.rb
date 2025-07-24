class SearchController < ApplicationController
  def index
    @results = {}
    @cities = City.order(:name)
    @categories = Category.order(:name)

    # Requirement 4.1 - Simple Search
    if params[:q].present?
      search_term = "%#{params[:q]}%"

      # Search cities
      @results[:cities] = City.where("name ILIKE ? OR country ILIKE ?", search_term, search_term)
                             .limit(12)
                             .page(params[:cities_page]).per(6)

      # Search accommodations
      @results[:accommodations] = Accommodation.joins(:city)
                                             .where("accommodations.name ILIKE ? OR cities.name ILIKE ? OR accommodations.amenities ILIKE ?",
                                                   search_term, search_term, search_term)
                                             .includes(:city)
                                             .limit(15)
                                             .page(params[:accommodations_page]).per(8)

      # Search activities
      @results[:activities] = Activity.joins(:city)
                                    .where("activities.name ILIKE ? OR activities.description ILIKE ? OR cities.name ILIKE ?",
                                          search_term, search_term, search_term)
                                    .includes(:city, :categories)
                                    .limit(15)
                                    .page(params[:activities_page]).per(8)

      # Search flights by airline or destination
      @results[:flights] = Flight.joins(:origin_city, :destination_city)
                                .where("flights.airline ILIKE ? OR origin_cities_flights.name ILIKE ? OR destination_cities_flights.name ILIKE ?",
                                      search_term, search_term, search_term)
                                .includes(:origin_city, :destination_city)
                                .limit(12)
                                .page(params[:flights_page]).per(6)
    end

    # Requirement 4.2 - Hierarchical Search
    apply_hierarchical_filters

    # Search suggestions for better UX
    @suggestions = generate_search_suggestions

    # Popular searches
    @popular_searches = [
      { term: 'museums', description: 'Cultural attractions and museums' },
      { term: 'beach', description: 'Beach destinations and activities' },
      { term: 'food tour', description: 'Culinary experiences and food tours' },
      { term: 'budget hotel', description: 'Affordable accommodation options' },
      { term: 'free activities', description: 'No-cost attractions and experiences' }
    ]
  end

  private

  def apply_hierarchical_filters
    # Filter by destination city
    if params[:destination_city_id].present?
      city = City.find(params[:destination_city_id])

      @results[:accommodations] = city.accommodations
                                     .includes(:city)
                                     .page(params[:accommodations_page]).per(8)

      @results[:activities] = city.activities
                                 .includes(:categories)
                                 .page(params[:activities_page]).per(8)

      @results[:flights_to] = city.arrival_flights
                                 .includes(:origin_city)
                                 .page(params[:flights_page]).per(6)
    end

    # Filter by activity category
    if params[:category_id].present?
      category = Category.find(params[:category_id])

      @results[:activities] = category.activities
                                    .includes(:city, :categories)
                                    .page(params[:activities_page]).per(8)

      # Also show cities that have activities in this category
      @results[:cities] = City.joins(activities: :categories)
                             .where(categories: { id: params[:category_id] })
                             .distinct
                             .page(params[:cities_page]).per(6)
    end

    # Filter by price range
    if params[:min_price].present? && params[:max_price].present?
      min_price = params[:min_price].to_f
      max_price = params[:max_price].to_f

      if @results[:accommodations]
        @results[:accommodations] = @results[:accommodations]
                                   .where(price_per_night: min_price..max_price)
      end

      if @results[:activities]
        @results[:activities] = @results[:activities]
                              .where(price: min_price..max_price)
      end

      if @results[:flights]
        @results[:flights] = @results[:flights]
                           .where(price: min_price..max_price)
      end
    end

    # Filter by rating
    if params[:min_rating].present?
      min_rating = params[:min_rating].to_f

      if @results[:accommodations]
        @results[:accommodations] = @results[:accommodations]
                                   .where('rating >= ?', min_rating)
      end

      if @results[:activities]
        @results[:activities] = @results[:activities]
                              .where('rating >= ?', min_rating)
      end
    end
  end

  def generate_search_suggestions
    suggestions = []

    # Suggest popular destinations
    popular_cities = City.joins(:destination_trips)
                        .group('cities.id')
                        .order('COUNT(trips.id) DESC')
                        .limit(5)

    popular_cities.each do |city|
      suggestions << {
        type: 'destination',
        text: city.name,
        subtitle: city.country,
        url: city_path(city)
      }
    end

    # Suggest popular categories
    Category.limit(3).each do |category|
      suggestions << {
        type: 'category',
        text: category.name,
        subtitle: "#{category.activities.count} activities",
        url: search_path(category_id: category.id)
      }
    end

    suggestions
  end
end