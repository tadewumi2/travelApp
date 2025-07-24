class TripComponent < ApplicationRecord
  belongs_to :trip
  belongs_to :component, polymorphic: true
end
