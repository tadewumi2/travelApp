class PagesController < ApplicationController
  def home
    @stats = {
      cities: City.count,
      flights: Flight.count,
      accommodations: Accommodation.count,
      activities: Activity.count
    }
  end

  def about
    @total_records = City.count + Flight.count + Accommodation.count + Activity.count
  end
end