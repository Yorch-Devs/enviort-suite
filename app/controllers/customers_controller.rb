class CustomersController < AuthenticatedController
  before_action :authorize_user
  before_action :customer, only: %i[show edit update destroy]

  def index
    @customers = Customer.all.order(:name)
  end

  def show; end

  def new
    @customer = Customer.new
  end

  def edit; end

  def create
    @customer = Customer.new(customer_params)

    respond_to do |format|
      if @customer.save
        format.html { redirect_to customer_url(@customer), notice: "Cliente ha sido creado exitosamente" }
      else
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @customer.update(customer_params)
        format.html { redirect_to customer_url(@customer), notice: "Cliente ha sido actualizado exitosamente" }
      else
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    if @customer.no_shipments_registered?
      @customer.destroy

      respond_to do |format|
        format.html { redirect_to customers_url, notice: "Cliente ha sido eliminado exitosamente" }
      end
    end
  end

  private

  def customer
    @customer ||= Customer.find(params[:id])
  end

  def customer_params
    params
      .require(:customer)
      .permit(:name, :phone, :phone_code, :address, :notes)
  end

  def authorize_user
    return if current_user.can?(CUSTOMERS_READ)

    user_not_authorized
  end
end
