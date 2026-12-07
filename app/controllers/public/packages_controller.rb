module Public
  class PackagesController < BasePublicController
    before_action :package

    def show
      redirect_to shipment_package_path(shipment, package)
    end

    private

    def shipment
      @shipment ||= Shipment.find(params[:shipment_id])
    end

    def package
      @package ||= shipment.packages.find(params[:id])
    end
  end
end
