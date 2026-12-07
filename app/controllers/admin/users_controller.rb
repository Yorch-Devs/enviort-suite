module Admin
  class UsersController < BaseAdminController
    before_action :user, only: %i[show edit update destroy]

    def index
      @users = UsersQueries::LoadNonSystemUsers.call
    end

    def show; end

    def new
      @create_user_form = AdminForms::Users::CreateUser.new
    end

    def create
      @create_user_form = AdminForms::Users::CreateUser.new(create_user_params)

      respond_to do |format|
        if @create_user_form.save
          format.html { redirect_to admin_user_path(@create_user_form.user), notice: 'El usuario ha sido agregado exitosamente' }
        else
          format.html { render :new, status: :unprocessable_entity }
        end
      end
    end

    def edit
      redirect_to admin_users_path unless user.employee?
      @update_user_form = AdminForms::Users::UpdateUser.new(initial_update_params)
    end

    def update
      redirect_to admin_users_path unless user.employee?
      @update_user_form = AdminForms::Users::UpdateUser.new(update_user_params)

      respond_to do |format|
        if @update_user_form.save
          format.html { redirect_to admin_user_path(user), notice: 'El usuario ha sido actualizado exitosamente' }
        else
          format.html { render :edit, status: :unprocessable_entity }
        end
      end
    end

    def destroy
      return unless user.employee?

      if user.no_shipments_registered?
        user.destroy
        redirect_to admin_users_path, notice: 'El usuario ha sido eliminado exitosamente'
      end
    end

    private

    def user
      @user ||= User.find(params[:id])
    end

    def create_user_params
      params
        .require(:admin_forms_users_create_user)
        .permit(
          :name, :email, :products_permissions, :customers_permissions, :recipients_permissions, :shipments_permissions,
          :trips_permissions, :expenses_permissions, :packages_statuses_permissions, :reports_permissions, :shipping_labels_permissions,
        )
    end

    def initial_update_params
      {
        user:,
        name: user.name,
        products_permissions: user.permissions.include?(PRODUCTS_READ),
        customers_permissions: user.permissions.include?(CUSTOMERS_READ),
        recipients_permissions: user.permissions.include?(RECIPIENTS_READ),
        shipments_permissions: user.permissions.include?(SHIPMENTS_READ),
        trips_permissions: user.permissions.include?(TRIPS_READ),
        expenses_permissions: user.permissions.include?(EXPENSES_READ),
        shipping_labels_permissions: user.permissions.include?(SHIPPING_LABELS_READ),
        packages_statuses_permissions: user.permissions.include?(PACKAGES_STATUSES_READ),
        reports_permissions: user.permissions.include?(REPORTS_READ)
      }
    end

    def update_user_params
      params
        .require(:admin_forms_users_update_user)
        .permit(
          :name, :products_permissions, :customers_permissions, :recipients_permissions, :shipments_permissions,
          :trips_permissions, :expenses_permissions, :shipping_labels_permissions, :packages_statuses_permissions,
          :reports_permissions
        )
        .merge({ user: })
    end
  end
end
