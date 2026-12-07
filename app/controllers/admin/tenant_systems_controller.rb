module Admin
  class TenantSystemsController < BaseAdminController
    skip_before_action :tenant_active?
    before_action :tenant_system

    def show; end

    def edit; end

    def update
      if tenant_system.update(tenant_system_params)
        Rails.logger.info "✅ TenantSystem updated manually by #{current_user.email}: #{tenant_system_params.inspect}"
        redirect_to admin_tenant_system_path(tenant_system), notice: 'Estatus del sistema actualizado'
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def tenant_system_params
      params_permitted = params.require(:tenant_system).permit(:status, :zone_fee, :overweight_limit_lb, :overweight_fee_per_lb)
      params_permitted.delete(:status) if current_user.owner?
      params_permitted
    end
  end
end
