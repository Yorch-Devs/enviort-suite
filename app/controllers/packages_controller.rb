class PackagesController < AuthenticatedController
  before_action :authorize_user
  before_action :package, only: %i[show edit update destroy]

  def show; end

  def create
    create_package_form = PackagesForms::CreatePackage.new(create_package_params)

    respond_to do |format|
      if create_package_form.save
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.replace('packages-table', partial: 'packages/packages', locals: { packages: shipment.packages.order(created_at: :desc) }),
            turbo_stream.replace('shipment-btn-actions', partial: 'shipments/show/btn_actions', locals: { shipment: }),
            turbo_stream.replace('balance-summary', partial: 'shipments/show/balance_summary', locals: { shipment: }),
            turbo_stream.replace('shipment-packages-status', partial: 'shipments/show/statuses/packages', locals: { packages: shipment.packages }),
            turbo_stream.replace(
              'package-form',
              partial: 'packages/form',
              locals: {
                model: PackagesForms::CreatePackage.new({ shipment: }),
                url: shipment_packages_path(shipment),
                method: :post
              }
            ),
          ]
        end
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            'package-form',
            partial: 'packages/form',
            locals: {
              model: create_package_form,
              url: shipment_packages_path(shipment),
              method: :post
            }
          )
        end
      end
    end
  end

  def edit
    @update_package_form = PackagesForms::UpdatePackage.new(edit_package_params)
  end

  def update
    update_package_form = PackagesForms::UpdatePackage.new(update_package_params)

    respond_to do |format|
      if update_package_form.update
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.replace('packages-table', partial: 'packages/packages', locals: { packages: shipment.packages.order(created_at: :desc) }),
            turbo_stream.replace('shipment-btn-actions', partial: 'shipments/show/btn_actions', locals: { shipment: }),
            turbo_stream.replace('balance-summary', partial: 'shipments/show/balance_summary', locals: { shipment: }),
            turbo_stream.update('package-frame', '')
          ]
        end
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            'package-form',
            partial: 'packages/form',
            locals: {
              model: update_package_form,
              url: shipment_package_path(shipment, package),
              method: :patch
            }
          )
        end
      end
    end
  end

  def destroy
    package.destroy

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.replace('packages-table', partial: 'packages/packages', locals: { packages: shipment.packages.order(created_at: :desc) }),
          turbo_stream.replace('shipment-btn-actions', partial: 'shipments/show/btn_actions', locals: { shipment: }),
          turbo_stream.replace('balance-summary', partial: 'shipments/show/balance_summary', locals: { shipment: }),
          turbo_stream.replace('shipment-packages-status', partial: 'shipments/show/statuses/packages', locals: { packages: shipment.packages })
        ]
      end
    end
  end

  private

  def shipment
    @shipment ||= Shipment.find(params[:shipment_id])
  end

  def package
    @package ||= shipment.packages.find(params[:id])
  end

  def create_package_params
    params
      .require(:packages_forms_create_package)
      .permit(:product_id, :price, :public_notes, :declaration, :package_insurance_plan_id, :weight_lb, :overweight_fee, :apply_zone_fee)
      .merge({ shipment: })
  end

  def edit_package_params
    package
      .slice(:product_id, :price, :public_notes, :declaration, :package_insurance_plan_id, :weight_lb, :overweight_fee)
      .merge({ package:, apply_zone_fee: package.zone_fee.positive? })
  end

  def update_package_params
    params
      .require(:packages_forms_update_package)
      .permit(:product_id, :price, :public_notes, :declaration, :package_insurance_plan_id, :weight_lb, :overweight_fee, :apply_zone_fee)
      .merge({ package: })
  end

  def authorize_user
    return if current_user.can?(SHIPMENTS_READ)

    user_not_authorized
  end
end
