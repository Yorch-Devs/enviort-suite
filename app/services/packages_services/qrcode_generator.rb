module PackagesServices
  class QrcodeGenerator
    def initialize(shipment_id, package_id)
      @shipment = Shipment.find(shipment_id)
      @package = @shipment.packages.find(package_id)
    end

    def call
      return if @package.qrcode.attached?

      qr_code = RQRCode::QRCode.new("#{ENV['APP_DOMAIN']}/public/shipments/#{@shipment.id}/packages/#{@package.id}")

      png = qr_code.as_png(size: 700)

      @package.qrcode.attach(
        io: StringIO.new(png.to_s),
        filename: "qrcode.png",
        content_type: "image/png"
      )
    end
  end
end
