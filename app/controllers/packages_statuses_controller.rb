class PackagesStatusesController < AuthenticatedController
  before_action :authorize_user
  before_action :trip, only: %i[packages]

  def index
    @trips = Trip.all.order(date: :desc)
  end

  def packages
    @packages = PackagesQueries::PackagesFilter.new(packages_filter_params).call
  end

  def update_status
    package.update(status_params)

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace("package-#{package.id}", partial: 'packages_statuses/package', locals: { package: })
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

  def status_params
    params.permit(:status)
  end

  def packages_filter_params
    { trip:, user: current_user }
  end

  def authorize_user
    return if current_user.can?(PACKAGES_STATUSES_READ)

    user_not_authorized
  end
end
