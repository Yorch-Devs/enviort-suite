class ShippingLabelsController < AuthenticatedController
  before_action :authorize_user
  before_action :trip, only: %i[packages attach attach_update]
  before_action :package, only: %i[attach attach_update]

  def index
    @trips = Trip.all.order(date: :desc)
  end

  def packages
    @packages = PackagesQueries::PackagesFilter.new(packages_filter_params).call
  end

  def attach
    @attach_shipping_label_form = ShippingLabelsForms::AttachShippingLabel.new(initial_shipping_label_params)
  end

  def attach_update
    @attach_shipping_label_form = ShippingLabelsForms::AttachShippingLabel.new(shipping_label_params)

    respond_to do |format|
      if @attach_shipping_label_form.save
        format.html do
          redirect_to attach_shipping_labels_path(trip_id: trip.id, package_id: package.id),
          notice: 'La información de la guia de rastreo ha sido agregada exitosamente'
        end
      else
        format.html { render :attach, status: :unprocessable_entity }
      end
    end
  end

  private

  def trip
    @trip ||= Trip.find(params[:trip_id])
  end

  def package
    @package ||= Package.find(params[:package_id])
  end

  def initial_shipping_label_params
    package
      .slice(:tracking_number, :carrier)
      .merge({ package:, trip: })
  end

  def shipping_label_params
    params
      .require(:shipping_labels_forms_attach_shipping_label)
      .permit(:tracking_number, :carrier, :file)
      .merge({ package:, trip: })
  end

  def packages_filter_params
    { trip:, user: current_user }
  end

  def authorize_user
    return if current_user.can?(SHIPPING_LABELS_READ)

    user_not_authorized
  end
end
