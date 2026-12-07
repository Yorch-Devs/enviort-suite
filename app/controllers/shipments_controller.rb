class ShipmentsController < AuthenticatedController
  include ShipmentsMixins::StatusesMixin

  before_action :authorize_user
  before_action :shipment, except: %i[index create]
  before_action :customer, only: %i[edit_customer update_customer]
  before_action :recipient, only: %i[edit_recipient update_recipient]

  def index
    @shipments = ShipmentsQueries::ShipmentsFilter.new(shipments_filter_params).call
  end

  def create
    return redirect_to shipments_path, alert: 'Se necesita un viaje registrado para crear un envio' if trip.blank?

    shipment = trip.shipments.create(user: current_user)
    ShipmentsJobs::QrcodeGeneratorJob.perform_later(shipment.id)
    redirect_to shipment_path(shipment)
  end

  def show
    @data = ShipmentsQueries::LoadShowData.new({ shipment: }).call
  end

  def destroy
    @shipment.destroy

    respond_to do |format|
      format.html { redirect_to shipments_url, notice: 'El envio ha sido cancelado' }
    end
  end

  def assign_customer
    add_customer_form = ShipmentsForms::AddCustomer.new(customer_shipment_params)

    respond_to do |format|
      if add_customer_form.update
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.replace('shipment-btn-actions', partial: 'shipments/show/btn_actions', locals: { shipment: }),
            turbo_stream.replace(
              'customer-section',
              partial: 'shipments/show/customer_info',
              locals: {
                shipment:,
                add_customer_form: ShipmentsForms::AddCustomer.new({ shipment: }),
                search_customer_form: ShipmentsForms::SearchCustomer.new
              }
            ),
          ]
        end
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            'customer-new-form',
            partial: 'shipments/forms/customer',
            locals: { add_customer_form: }
          )
        end
      end
    end
  end

  def search_customers
    search_customer_form = ShipmentsForms::SearchCustomer.new(search_customer_params)

    respond_to do |format|
      if search_customer_form.valid?
        customers = CustomersQueries::SearchCustomers.new(search_customer_params).call

        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            'customer-search-results',
            partial: 'shipments/customers/search_results',
            locals: { customers: }
          )
        end
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            'customer-search-form',
            partial: 'shipments/forms/customer_search',
            locals: { search_customer_form: }
          )
        end
      end
    end
  end

  def assign_recipient
    add_recipient_form = ShipmentsForms::AddRecipient.new(recipient_shipment_params)

    respond_to do |format|
      if add_recipient_form.update
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.replace('shipment-btn-actions', partial: 'shipments/show/btn_actions', locals: { shipment: }),
            turbo_stream.replace(
              'recipient-section',
              partial: 'shipments/show/recipient_info',
              locals: {
                shipment:,
                add_recipient_form: ShipmentsForms::AddRecipient.new({ shipment: }),
                search_recipient_form: ShipmentsForms::SearchRecipient.new
              }
            ),
          ]
        end
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            'recipient-new-form',
            partial: 'shipments/forms/recipient',
            locals: { add_recipient_form: }
          )
        end
      end
    end
  end

  def search_recipients
    search_recipient_form = ShipmentsForms::SearchRecipient.new(search_recipient_params)

    respond_to do |format|
      if search_recipient_form.valid?
        recipients = RecipientsQueries::SearchRecipients.new(search_recipient_params).call

        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            'recipient-search-results',
            partial: 'shipments/recipients/search_results',
            locals: { recipients: }
          )
        end
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            'recipient-search-form',
            partial: 'shipments/forms/recipient_search',
            locals: { search_recipient_form: }
          )
        end
      end
    end
  end

  def confirm; end

  def shipment_confirm
    confirm_shipment_form = ShipmentsForms::ConfirmShipment.new(confirm_shipment_params)

    if confirm_shipment_form.save
      redirect_to shipment_path(shipment), notice: 'El número de envio ha sido agregado exitosamente'
    else
      redirect_to shipment_path(shipment), alert: 'El número de envio no se pudo asignar. Favor de contactar a soporte'
    end
  end

  def update_status
    if update_status_params[:status] == SHIPMENT_SAVED_STATUS || update_status_params[:status] == SHIPMENT_EDITABLE_STATUS
      shipment.update(update_status_params)
      redirect_to shipment_path(@shipment), notice: 'El estado del envio ha sido actualizado correctamente'
    else
      redirect_to shipment_path(@shipment), alert: 'El estado del envio no se pudo actualizar. Favor de contactar a soporte'
    end
  end

  def edit_customer
    @update_customer_form = ShipmentsForms::UpdateCustomer.new(edit_customer_params)
  end

  def update_customer
    update_customer_form = ShipmentsForms::UpdateCustomer.new(update_customer_params)

    respond_to do |format|
      if update_customer_form.update
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.update('customer-frame', ''),
            turbo_stream.replace(
              'customer-section',
              partial: 'shipments/show/customer_info',
              locals: {
                shipment:,
                add_customer_form: ShipmentsForms::AddCustomer.new({ shipment: }),
                search_customer_form: ShipmentsForms::SearchCustomer.new
              }
            ),
          ]
        end
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace('edit-customer-form', partial: 'shipments/forms/edit_customer', locals: { update_customer_form: })
        end
      end
    end
  end

  def edit_recipient
    @update_recipient_form = ShipmentsForms::UpdateRecipient.new(edit_recipient_params)
  end

  def update_recipient
    update_recipient_form = ShipmentsForms::UpdateRecipient.new(update_recipient_params)

    respond_to do |format|
      if update_recipient_form.update
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.update('recipient-frame', ''),
            turbo_stream.replace(
              'recipient-section',
              partial: 'shipments/show/recipient_info',
              locals: {
                shipment:,
                add_recipient_form: ShipmentsForms::AddRecipient.new({ shipment: }),
                search_recipient_form: ShipmentsForms::SearchRecipient.new
              }
            ),
          ]
        end
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace('edit-recipient-form', partial: 'shipments/forms/edit_recipient', locals: { update_recipient_form: })
        end
      end
    end
  end

  private

  def shipment
    @shipment ||= Shipment.find(params[:id])
  end

  def trip
    @trip ||= Trip.order(date: :desc).first
  end

  def customer
    @customer ||= Customer.find(params[:customer_id])
  end

  def recipient
    @recipient ||= Recipient.find(params[:recipient_id])
  end

  def shipments_filter_params
    { trip:, user: current_user }
  end

  def search_customer_params
    params
      .require(:shipments_forms_search_customer)
      .permit(:name, :phone)
  end

  def search_recipient_params
    params
      .require(:shipments_forms_search_recipient)
      .permit(:name, :phone, :zip_code)
  end

  def confirm_shipment_params
    { shipment:, trip: }
  end

  def update_status_params
    params
      .require(:shipment)
      .permit(:status)
  end

  def customer_shipment_params
    params
      .require(:shipments_forms_add_customer)
      .permit(:customer_id, :name, :phone, :phone_code, :address, :notes)
      .merge({ shipment: })
  end

  def recipient_shipment_params
    params
      .require(:shipments_forms_add_recipient)
      .permit(:name, :phone, :city, :state, :zip_code, :delivery_type, :pickup_location, :home_address, :recipient_id)
      .merge({ shipment: })
  end

  def edit_customer_params
    {
      shipment:,
      customer:,
      name: customer.name,
      phone: customer.phone,
      phone_code: customer.phone_code,
      address: customer.address,
      notes: customer.notes,
    }
  end

  def update_customer_params
    params
      .require(:shipments_forms_update_customer)
      .permit(:name, :phone, :phone_code, :address, :notes)
      .merge({ shipment:, customer: })
  end

  def edit_recipient_params
    {
      shipment:,
      recipient:,
      name: recipient.name,
      phone: recipient.phone,
      city: recipient.city,
      state: recipient.state,
      zip_code: recipient.zip_code,
      delivery_type: recipient.delivery_type,
      pickup_location: recipient.pickup_location,
      home_address: recipient.home_address,
    }
  end

  def update_recipient_params
    params
      .require(:shipments_forms_update_recipient)
      .permit(:name, :phone, :city, :state, :zip_code, :delivery_type, :pickup_location, :home_address)
      .merge({ shipment:, recipient: })
  end

  def authorize_user
    return if current_user.can?(SHIPMENTS_READ)

    user_not_authorized
  end
end
