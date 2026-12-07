module PdfsServices
  class ReceiptPdfGenerator
    HEADER_BG     = 'F3F4F6'
    BORDER_COLOR  = 'E5E7EB'
    LOGO_PATH     = Rails.root.join('app/assets/images/enviort-logo-square.png')
    FONT_PDF      = 'Helvetica'
    PAGE_SIZE     = 'A4'
    MARGIN        = 40

    def initialize(data)
      @data = data
      @helpers = ApplicationController.helpers
    end

    def call
      Prawn::Document.new(page_size: PAGE_SIZE, margin: MARGIN) do |pdf|
        pdf.font FONT_PDF

        render_header(pdf)
        render_shipment_info(pdf)
        render_packages_table(pdf)
        render_total(pdf)
        render_observations(pdf)
        render_next_trip_date(pdf)
        render_terms(pdf)
        render_signature_line(pdf)
      end.render
    end

    private

    def esc(value)
      value.to_s.gsub('&', '&amp;').gsub('<', '&lt;').gsub('>', '&gt;')
    end

    def render_header(pdf)
      top = pdf.cursor
      box_height = 70

      pdf.bounding_box([0, top], width: 85, height: 85) do
        pdf.image LOGO_PATH.to_s, width: 85 if File.exist?(LOGO_PATH)
      end

      pdf.bounding_box([pdf.bounds.width - 320, top], width: 320, height: box_height) do
        pdf.text 'Paqueteria Martinez Memphis', size: 18, style: :bold, align: :right
        pdf.text 'Servicio de Paquetería', size: 10, align: :right
        pdf.text '3690 Jackson Ave, Memphis TN 38108', size: 10, align: :right
        pdf.text 'Tel: (+1) 901 489 3852', size: 10, align: :right
      end

      pdf.move_down 30
    end

    def render_shipment_info(pdf)
      top = pdf.cursor
      info_width = pdf.bounds.width - 130
      qr_size = 130

      pdf.bounding_box([0, top], width: info_width) do
        pdf.text "Envio M#{esc(@data[:shipment_number])}", size: 20, style: :bold
        pdf.text "Viaje: #{esc(@data[:trip_readable])}", size: 12, style: :bold
        pdf.text "Fecha de venta: #{esc(@data[:registered_at_readable])}", size: 10, style: :bold
        pdf.text "Tiempo de entrega: 2 A 3 SEMANAS A PARTIR DEL MARTES", size: 11, style: :bold
        pdf.move_down 8

        pdf.text "Cliente: <b>#{esc(@data[:customer_name])}</b>", size: 10, inline_format: true
        pdf.text "Teléfono: <b>#{esc(@data[:customer_phone])}</b>", size: 10, inline_format: true
        pdf.text "Dirección: <b>#{esc(@data[:customer_address])}</b>", size: 10, inline_format: true

        pdf.move_down 8

        pdf.text "Destino: <b>#{esc(@data[:recipient_name])}</b>", size: 10, inline_format: true
        pdf.text "Teléfono: <b>#{esc(@data[:recipient_phone])}</b>", size: 10, inline_format: true
        pdf.text "Dirección: <b>#{esc(@data[:recipient_address])}</b>", size: 10, inline_format: true
      end

      if @data[:qrcode].attached?
        pdf.bounding_box([pdf.bounds.width - qr_size, top], width: qr_size, height: qr_size) do
          pdf.image StringIO.new(@data[:qrcode].blob.download), width: qr_size, height: qr_size
        end
      end

      pdf.move_down 50
    end

    def render_packages_table(pdf)
      header = %w[Nombre Peso\ (lb) Cargo\ por\ sobrepeso Precio Seguro Cargo\ por\ zona Total]

      data = @data[:packages].map do |package|
        [
          esc(package.name),
          esc(package.weight_lb.presence || '--'),
          esc(@helpers.currency_readable(package.overweight_fee)),
          esc(@helpers.currency_readable(package.price)),
          esc(@helpers.currency_readable(package.insurance_cost)),
          esc(@helpers.currency_readable(package.zone_fee)),
          esc(@helpers.currency_readable(package.total_price)),
        ]
      end

      pdf.table([header] + data, width: pdf.bounds.width) do |t|
        t.cells.padding = 4
        t.cells.size = 9
        t.cells.borders = [:top, :bottom, :left, :right]
        t.cells.border_color = BORDER_COLOR
        t.row(0).background_color = HEADER_BG
        t.row(0).font_style = :bold
        t.column(0).align = :center
        t.column(1).align = :center
        t.column(2).align = :right
        t.column(3).align = :right
        t.column(4).align = :right
        t.column(5).align = :right
        t.column(6).align = :right
      end
    end

    def render_total(pdf)
      pdf.move_down 8
      total = esc(@helpers.currency_readable(@data[:total_spent]))
      pdf.text "<b>Total: #{total}</b>", align: :right, size: 12, inline_format: true
    end

    def render_observations(pdf)
      pdf.move_down 15
      pdf.text 'Declaraciones:', size: 10, style: :bold
      pdf.move_down 6

      @data[:packages].each do |package|
        pdf.text "<u><b>#{esc(package.name)}</b></u>: #{esc(package.declaration_readable)}", size: 9, inline_format: true
        pdf.move_down 3
      end
    end

    def render_next_trip_date(pdf)
      pdf.move_down 4

      if @data[:next_trip_date_readable]
        pdf.text "<b>SIGUIENTE VIAJE: #{esc(@data[:next_trip_date_readable])}</b>", size: 12, inline_format: true, align: :center
      end
    end

    def render_terms(pdf)
      pdf.move_down 6

      terms = [
        '<b>PAQUETERÍA MARTÍNEZ TÉRMINOS Y CONDICIONES</b>',
        '<b>Acuerdo de Términos:</b> Adjunto el contrato con los términos y condiciones de PAQUETERÍA MARTÍNEZ para el servicio terrestre que será proporcionado hacia México. Estos términos están sujetos a cambios sin aviso previo. Al darnos tu paquete para entregar a tu destino, aceptas todos los términos y condiciones en este formulario, así como los términos y condiciones de una tercera organización envuelta en el proceso de entrega.',
        '<b>Empaque Adecuado y Completar al Formulario de Declaración:</b> El cliente es responsable de empacar adecuadamente sus pertenencias y de completar el formulario de PAQUETERÍA MARTÍNEZ, si el cliente está proporcionando la información necesaria para completar este formulario de envío a un representante de servicio al cliente, usted es responsable de proporcionar la información correcta, si se emite el número total de bultos y/o en peso por paquete, nuestra facturación será basada en nuestra mejor estimación sobre el número de paquetes y/o peso determinado por nosotros, debes entregar una lista detallando completamente todos los artículos en las caja(s) que serán enviadas.',
        '<b>Responsabilidad de Pago:</b> El remitente es el principal responsable de todos los gastos de envío y en dado caso, si la devolución de tu paquete es requerida, también tendrás que pagar por los gastos involucrados en la devolución. PAQUETERÍA MARTÍNEZ requiere el pago completo a la hora de recoger.',
        '<b>Restricciones a Nuestras Responsabilidades:</b> Daños ocurridos en el paquete por empaque inadecuado y/o insuficiente. Por la pérdida o daño de artículos prohibidos. Por la pérdida parcial daño o retraso causado por hechos o situaciones que no podamos controlar, pero no limitadas a las condiciones meteorológicas, huelgas, asaltos, actos gubernamentales, atrasos aduanales, días de fiesta o fallos mecánicos en su paquete.',
        '<b>Tiempo de Entrega:</b> El tiempo de entrega de PAQUETERÍA MARTÍNEZ es de 2 a 3 semanas hábiles.',
        '<b>Artículos Prohibidos:</b> El remitente declara que no está enviando dinero en efectivo, explosivos, armas, joyas, químicos, y/o mercancía comercial no declarada.',
        '<b>En caso de Pérdida total de paquete:</b> El seguro cubre todo tipo de riesgos. El costo del seguro es del 20% del valor declarado por el cliente. Si el envío está asegurado, Paquetería Martínez cubre el 100% del costo declarado al momento de dejar de su envío y asegurar su envío.',
        '<b>SIN SEGURO NO SOMOS RESPONSABLES DE NINGÚN REEMBOLSO EN EFECTIVO</b>'
      ]

      terms.each do |paragraph|
        pdf.text paragraph, size: 6, inline_format: true
        pdf.move_down 5
      end
    end

    def render_signature_line(pdf)
      pdf.move_down 30
      pdf.text '_' * 45, align: :center
      pdf.text 'Firma del cliente', align: :center, size: 10
    end
  end
end
