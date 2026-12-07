module ShipmentsQueries
  class LoadShowData
    def initialize(options = {})
      @shipment = options[:shipment]
    end

    def call
      {
        packages:,
        payments:,
        add_customer_form: ShipmentsForms::AddCustomer.new({ shipment: @shipment }),
        add_recipient_form: ShipmentsForms::AddRecipient.new({ shipment: @shipment }),
        search_customer_form: ShipmentsForms::SearchCustomer.new,
        search_recipient_form: ShipmentsForms::SearchRecipient.new,
        create_package_form: PackagesForms::CreatePackage.new({ shipment: @shipment }),
        create_payment_form: PaymentsForms::CreatePayment.new({ shipment: @shipment }),
      }
    end

    private

    def packages
      @packages ||= @shipment
                    .packages
                    .order(created_at: :desc)
    end

    def payments
      @payments ||= @shipment
                    .payments
                    .order(created_at: :desc)
    end
  end
end
