class TripsController < AuthenticatedController
  before_action :authorize_user
  before_action :trip, only: %i[show edit update destroy]

  def index
    @trips = Trip.all.order(date: :desc)
  end

  def show
    @shipments = ShipmentsQueries::ShipmentsFilter.new(shipments_filter_params).call
  end

  def new
    @trip = Trip.new
  end

  def edit; end

  def create
    @trip = Trip.new(trip_params)

    respond_to do |format|
      if @trip.save
        format.html { redirect_to trip_url(@trip), notice: "Viaje ha sido creado existosamente" }
      else
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if trip.update(trip_params)
        format.html { redirect_to trip_url(trip), notice: "Viaje ha sido actualizado existosamente" }
      else
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    if trip.no_shipments_registered?
      trip.destroy

      respond_to do |format|
        format.html { redirect_to trips_url, notice: "Viaje ha sido eliminado existosamente." }
      end
    end
  end

  private

  def trip
    @trip ||= Trip.find(params[:id])
  end

  def shipments_filter_params
    { trip:, user: current_user }
  end

  def trip_params
    params
      .require(:trip)
      .permit(:date)
  end

  def authorize_user
    return if current_user.can?(TRIPS_READ)

    user_not_authorized
  end
end
