module PaymentsHelper
  include PaymentsMixins::AvailablePaymentMethodsMixin

  def payment_method_readable(payment_method)
    case payment_method
    when CASH_PAYMENT_METHOD then 'Efectivo'
    when CARD_PAYMENT_METHOD then 'Tarjeta'
    when ZELLE_PAYMENT_METHOD then 'Zelle'
    end
  end
end
