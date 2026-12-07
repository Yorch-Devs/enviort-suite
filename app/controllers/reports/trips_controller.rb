# app/controllers/reports/trips_controller.rb

module Reports
  class TripsController < BaseReportsController
    def index
      @trips = Trip.all.order(date: :desc)
    end

    def show
      @trip = Trip.find(params[:id])
      @shipments = @trip.shipments.registered.includes(:user, :packages, :payments).order(registered_at: :desc)
    end
  end
end
