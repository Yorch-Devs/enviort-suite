module DashboardServices
  class LoadIndexData
    def initialize(today_date)
      @from_date = today_date - 30.days
    end

    def call
      {
        trips:,
        products:,
        shipments:,
        customers:,
      }
    end

    private

    def trips
      @trips ||= Trip.where('date >= ?', @from_date)
    end

    def shipments
      @shipments ||= Shipment
                     .registered
                     .where('registered_at >= ?', @from_date)
    end

    def products
      @products ||= Product.where('created_at >= ?', @from_date)
    end

    def customers
      @customers ||= Customer.where('created_at >= ?', @from_date)
    end
  end
end
