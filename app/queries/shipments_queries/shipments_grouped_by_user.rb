module ShipmentsQueries
  class ShipmentsGroupedByUser
    def initialize(shipments)
      @shipments = shipments
    end

    def call
      @shipments
        .group(:user_id)
        .count
    end
  end
end
