module PdfsServices
  class TicketsPdfGenerator
    PAGE_WIDTH = 4 * 72   # 4 pulgadas
    PAGE_HEIGHT = 6 * 72  # 6 pulgadas

    def initialize(shipment)
      @shipment = shipment
    end

    def call
      Prawn::Document.new(page_size: [PAGE_WIDTH, PAGE_HEIGHT],margin: [15, 15, 15, 15]) do |pdf|
        pdf.font 'Helvetica'

        packages.each_with_index do |package, index|
          pdf.start_new_page if index.positive?

          render_shipment_header(pdf)
          render_default_sender_block(pdf, package)
          render_divider(pdf)
          render_package_and_recipient(pdf, package)
        end
      end.render
    end

    private

    def packages
      @packages ||= @shipment.packages
    end

    def render_shipment_header(pdf)
      pdf.text "Envio M#{esc(@shipment.shipment_number)}", size: 35, style: :bold
      pdf.move_down 15
    end

    def render_default_sender_block(pdf, package)
      top = pdf.cursor
      qr_size = 110

      pdf.bounding_box([0, top], width: pdf.bounds.width - qr_size - 10) do
        pdf.move_down 10
        pdf.text esc(@shipment.recipient_name), size: 16, style: :bold
        pdf.text "TEL: #{esc(@shipment.recipient_phone)}", size: 13
      end

      if package.qrcode.attached?
        pdf.bounding_box([pdf.bounds.width - qr_size, top], width: qr_size, height: qr_size) do
          pdf.image StringIO.new(package.qrcode.blob.download), width: qr_size, height: qr_size
        end
      end

      pdf.move_down 5
      pdf.text esc(@shipment.recipient_address), size: 12
      pdf.move_down 5
    end

    def render_divider(pdf)
      pdf.move_down 5
      pdf.stroke_horizontal_rule
      pdf.move_down 8
    end

    def render_package_and_recipient(pdf, package)
      pdf.text esc(package.name), size: 25, style: :bold, align: :right
      pdf.move_down 2
      pdf.text esc(package.public_notes_readable), size: 13, align: :right
      pdf.move_down 2
    end

    def esc(value)
      value
        .to_s
        .gsub('&', '&amp;')
        .gsub('<', '&lt;')
        .gsub('>', '&gt;')
    end
  end
end
