module PackagesJobs
  class QrcodeGeneratorJob < ApplicationJob
    queue_as :default

    def perform(shipment_id, package_id)
      qrcode_generator_service = PackagesServices::QrcodeGenerator.new(shipment_id, package_id)
      qrcode_generator_service.call
    end
  end
end
