module PaymentsQueries
  class PaymentsGroupedByUser
    def initialize(shipments)
      @shipments = shipments
    end

    def call
      Payment
        .joins(:shipment)
        .merge(@shipments)
        .group('shipments.user_id')
        .sum(:amount)
    end
  end
end
