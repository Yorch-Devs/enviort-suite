module ReportsQueries
  module UsersSales
    class LoadShowData
      include PaymentsMixins::AvailablePaymentMethodsMixin

      DEFAULT_PAYMENT_AMOUNT = 0

      def initialize(options = {})
        @user         = options[:user]
        @report_date  = options[:report_date]
      end

      def call
        {
          total_paid:,
          total_paid_by_cash:,
          total_paid_by_zelle:,
          total_paid_by_card:,
          shipments:,
        }
      end

      private

      def total_paid_by_cash
        payments_by_method[CASH_PAYMENT_METHOD] || DEFAULT_PAYMENT_AMOUNT
      end

      def total_paid_by_zelle
        payments_by_method[ZELLE_PAYMENT_METHOD] || DEFAULT_PAYMENT_AMOUNT
      end

      def total_paid_by_card
        payments_by_method[CARD_PAYMENT_METHOD] || DEFAULT_PAYMENT_AMOUNT
      end

      def total_paid
        payments_by_method.values.sum
      end

      def payments_by_method
        @payments_by_method ||= payments
                                .group(:payment_method)
                                .sum(:amount)
      end

      def payments
        @payments ||= Payment
                      .joins(:shipment)
                      .merge(shipments)
      end

      def shipments
        @shipments ||= @user
                       .shipments
                       .registered_per_day(@report_date)
      end
    end
  end
end
