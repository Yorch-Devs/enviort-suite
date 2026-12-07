module ShipmentsServices
  class QrcodeGenerator
    def initialize(shipment_id)
      @shipment = Shipment.find(shipment_id)
    end

    def call
      return if @shipment.qrcode.attached?

      qr_code = RQRCode::QRCode.new("#{ENV['APP_DOMAIN']}/public/shipments/#{@shipment.id}")

      png = qr_code.as_png(size: 700)

      @shipment.qrcode.attach(
        io: StringIO.new(png.to_s),
        filename: "qrcode.png",
        content_type: "image/png"
      )
    end
  end
end
