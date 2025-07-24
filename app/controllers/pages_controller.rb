class PagesController < ApplicationController
  def home
    @stats = {
      cities: City.count,
      flights: defined?(Flight) ? Flight.count : 0,
      accommodations: defined?(Accommodation) ? Accommodation.count : 0,
      activities: defined?(Activity) ? Activity.count : 0
    }
  end

  def about
    @total_records = City.count +
                    (defined?(Flight) ? Flight.count : 0) +
                    (defined?(Accommodation) ? Accommodation.count : 0) +
                    (defined?(Activity) ? Activity.count : 0)
  end
end