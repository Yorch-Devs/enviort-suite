class PaymentsController < AuthenticatedController
  before_action :authorize_user
  before_action :payment, only: %i[destroy]

  def create
    create_payment_form = PaymentsForms::CreatePayment.new(create_payment_form_params)

    respond_to do |format|
      if create_payment_form.save
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.replace('payments-table', partial: 'payments/payments', locals: { payments: shipment.payments.order(created_at: :desc) }),
            turbo_stream.replace('shipment-btn-actions', partial: 'shipments/show/btn_actions', locals: { shipment: }),
            turbo_stream.replace('balance-summary', partial: 'shipments/show/balance_summary', locals: { shipment: }),
            turbo_stream.replace('shipment-payments-status', partial: 'shipments/show/statuses/payments', locals: { shipment: }),
            turbo_stream.replace(
              'payment-form',
              partial: 'payments/form',
              locals: {
                model: PaymentsForms::CreatePayment.new({ shipment: }),
                url: shipment_payments_path(shipment),
                method: :post,
                shipment:,
              }
            )
          ]
        end
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            'payment-form',
            partial: 'payments/form',
            locals: {
              model: create_payment_form,
              url: shipment_payments_path(shipment),
              method: :post,
              shipment:,
            }
          )
        end
      end
    end
  end

  def destroy
    payment.destroy

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.replace('payments-table', partial: 'payments/payments', locals: { payments: shipment.payments.order(created_at: :desc) }),
          turbo_stream.replace('shipment-btn-actions', partial: 'shipments/show/btn_actions', locals: { shipment: }),
          turbo_stream.replace('balance-summary', partial: 'shipments/show/balance_summary', locals: { shipment: }),
          turbo_stream.replace('shipment-payments-status', partial: 'shipments/show/statuses/payments', locals: { shipment: }),
        ]
      end
    end
  end

  private

  def payment
    @payment ||= shipment.payments.find(params[:id])
  end

  def shipment
    @shipment ||= Shipment.find(params[:shipment_id])
  end

  def create_payment_form_params
    params
      .require(:payments_forms_create_payment)
      .permit(:amount, :payment_method)
      .merge({ shipment: })
  end

  def authorize_user
    return if current_user.can?(SHIPMENTS_READ)

    user_not_authorized
  end
end
