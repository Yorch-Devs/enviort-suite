module PackagesQueries
  class PackagesFilter < BaseQuery
    def initialize(options = {})
      @trip = options[:trip]
      @user = options[:user]
    end

    def call
      return [] if @trip.blank?

      packages_found = packages
      packages_found = packages_found.where(shipments: { user_id: @user.id }) if user_employee?
      packages_found.preload(:shipment, :product).order(:created_at)
    end

    private

    def packages
      @packages ||= @trip.packages
    end

    def user_employee?
      @user&.employee?
    end
  end
end
