module Public
  class ShipmentsController < BasePublicController
    before_action :shipment

    def show; end

    def receipt
      ShipmentsServices::QrcodeGenerator.new(shipment.id).call
      @data = ShipmentsQueries::LoadReceiptData.new(shipment).call
      pdf = PdfsServices::ReceiptPdfGenerator.new(@data).call
      send_data pdf, filename: "receipt.pdf", type: 'application/pdf', disposition: 'inline'
    end

    def tickets
      ensure_qrcodes_are_generated
      pdf = PdfsServices::TicketsPdfGenerator.new(shipment).call
      send_data pdf, filename: "tickets.pdf", type: 'application/pdf', disposition: 'inline'
    end

    private

    def shipment
      @shipment ||= Shipment.find(params[:id])
    end

    def ensure_qrcodes_are_generated
      shipment.packages.each do |package|
        qrcode_generator_service = PackagesServices::QrcodeGenerator.new(shipment.id, package.id)
        qrcode_generator_service.call
      end
    end
  end
end
