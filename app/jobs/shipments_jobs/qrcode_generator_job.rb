module ShipmentsJobs
  class QrcodeGeneratorJob < ApplicationJob
    queue_as :default

    def perform(shipment_id)
      qrcode_generator_service = ShipmentsServices::QrcodeGenerator.new(shipment_id)
      qrcode_generator_service.call
    end
  end
end
