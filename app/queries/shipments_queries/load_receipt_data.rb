module ShipmentsQueries
  class LoadReceiptData
    include RecipientsMixins::DeliveryTypesMixin

    def initialize(shipment)
      @shipment = shipment
    end

    def call
      {
        packages:,
        total_spent:,
        shipment_number:,
        trip_readable:,
        customer_name:,
        customer_phone:,
        customer_address:,
        recipient_name:,
        recipient_phone:,
        recipient_address:,
        registered_at_readable:,
        next_trip_date_readable:,
        qrcode:,
      }
    end

    private

    def packages
      @packages ||= @shipment
                    .packages
                    .order(created_at: :asc)
    end

    def total_spent
      @total_spent ||= packages.sum(&:total_price)
    end

    def shipment_number
      @shipment.shipment_number
    end

    def trip_readable
      @trip_readable ||= @shipment.trip_readable
    end

    def registered_at_readable
      @shipment.registered_at_readable
    end

    def next_trip_date_readable
      if @shipment.next_trip_date.present?
        I18n.l(@shipment.next_trip_date.to_time, format: :long).upcase
      else
        nil
      end
    end

    def customer_name
      @shipment.customer_name.presence || '--'
    end

    def customer_phone
      return '--' if @shipment.customer_phone.blank? || @shipment.customer_phone_code.blank?

      "#{@shipment.customer_phone_code} #{@shipment.customer_phone}"
    end

    def customer_address
      @shipment.customer_address.presence || '--'
    end

    def recipient_name
      @shipment.recipient_name.presence || '--'
    end

    def recipient_phone
      @shipment.recipient_phone.presence || '--'
    end

    def recipient_address
      @shipment.recipient_address.presence || '--'
    end

    def qrcode
      @shipment.qrcode
    end
  end
end
