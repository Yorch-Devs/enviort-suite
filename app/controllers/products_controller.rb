class ProductsController < AuthenticatedController
  before_action :authorize_user
  before_action :product, only: %i[ show edit update destroy ]

  def index
    @products = Product.all.order(:name)
  end

  def new
    @product = Product.new
  end

  def edit; end

  def create
    @product = Product.new(product_params)

    respond_to do |format|
      if @product.save
        format.html { redirect_to products_path, notice: "El producto ha sido creado exitosamente" }
      else
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @product.update(product_params)
        format.html { redirect_to products_path, notice: "El producto ha sido actualizado exitosamente" }
      else
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @product.destroy

    respond_to do |format|
      format.html { redirect_to products_url, notice: "El producto ha sido eliminado exitosamente" }
    end
  end

  private

  def product
    @product ||= Product.find(params[:id])
  end

  def product_params
    params
      .require(:product)
      .permit(:name, :price)
  end

  def authorize_user
    return if current_user.can?(PRODUCTS_READ)

    user_not_authorized
  end
end
