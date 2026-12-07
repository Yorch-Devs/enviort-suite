module ShipmentsQueries
  class ShipmentsFilter < BaseQuery
    def initialize(options)
      @trip = options[:trip]
      @user = options[:user]
    end

    def call
      return [] if @trip.blank?

      shipments_found = shipments
      shipments_found = shipments_found.where(user: @user) if user_employee?
      shipments_found
        .includes(:user)
        .order(registered_at: :desc)
    end

    private

    def shipments
      @shipments ||= @trip.shipments
    end

    def user_employee?
      @user&.employee?
    end
  end
end
