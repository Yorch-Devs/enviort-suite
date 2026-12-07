module PaymentsMixins
  module AvailablePaymentMethodsMixin
    CASH_PAYMENT_METHOD   = 'CASH'.freeze
    CARD_PAYMENT_METHOD   = 'CARD'.freeze
    ZELLE_PAYMENT_METHOD  = 'ZELLE'.freeze

    ALL_PAYMENT_METHODS = [
      CASH_PAYMENT_METHOD,
      CARD_PAYMENT_METHOD,
      ZELLE_PAYMENT_METHOD
    ].freeze
  end
end
