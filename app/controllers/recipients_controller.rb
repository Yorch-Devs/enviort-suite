class RecipientsController < AuthenticatedController
  before_action :authorize_user
  before_action :recipient, only: %i[ show edit update destroy ]

  def index
    @recipients = Recipient.all.order(:name)
  end

  def show; end

  def new
    @recipient = Recipient.new
  end

  def edit; end

  def create
    @recipient = Recipient.new(recipient_params)

    respond_to do |format|
      if @recipient.save
        format.html { redirect_to recipient_url(@recipient), notice: "El destino ha sido creado exitosamente" }
      else
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @recipient.update(recipient_params)
        format.html { redirect_to recipient_url(@recipient), notice: "El destino ha sido actualizado exitosamente" }
      else
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    if @recipient.no_shipments_registered?
      @recipient.destroy

      respond_to do |format|
        format.html { redirect_to recipients_url, notice: "El destino ha sido eliminado exitosamente" }
      end
    end
  end

  private

  def recipient
    @recipient ||= Recipient.find(params[:id])
  end

  def recipient_params
    params
      .require(:recipient)
      .permit(
        :name, :phone, :city, :state, :zip_code, :delivery_type, :pickup_location,
        :home_address, :zip_code
      )
  end

  def authorize_user
    return if current_user.can?(RECIPIENTS_READ)

    user_not_authorized
  end
end
