class SeedDevData
  class << self
    include CustomersMixins::PhoneCodesMixin
    include PackagesMixins::StatusesMixin
    include PaymentsMixins::AvailablePaymentMethodsMixin
    include RecipientsMixins::DeliveryTypesMixin
    include ShipmentsMixins::StatusesMixin
    include TenantMixins::InvoiceStatuses
    include UserPermissionsMixins::PermissionsMixin
    include UsersMixins::RolesMixin

    SHIPMENTS_COUNT           = 10
    PACKAGES_PER_SHIPMENT     = 3
    DAYS_BEFORE_TRIP_MIN      = 4
    DAYS_BEFORE_TRIP_MAX      = 10

    PUBLIC_NOTES = [
      '30x40x20 cm, 5kg',
      '45x35x25 cm, 8.5kg',
      '20x20x20 cm, 2kg',
      '60x50x40 cm, 15kg',
      '25x25x30 cm, 3.2kg'
    ].freeze

    CUSTOMER_ADDRESSES = [
      'Av. Salk 635, Col. Progreso, San Luis Potosí',
      'Calle Reforma 120, Col. Centro, San Luis Potosí',
      'Blvd. Juan Pablo II 890, Col. Lomas, San Luis Potosí',
      'Av. Universidad 45, Col. Tequisquiapan, San Luis Potosí',
      'Calle Venustiano Carranza 210, Col. Del Valle, San Luis Potosí'
    ].freeze

    CUSTOMER_NOTES = [
      'Prefiere que le llamen antes de entregar',
      'Solo recibe en horario de tarde',
      'Cliente frecuente, entrega sin contratiempos',
      'Domicilio de difícil acceso, avisar con tiempo',
      'Prefiere recoger en sucursal en lugar de entrega a domicilio'
    ].freeze

    DECLARATIONS = [
      'Caja rota en la esquina superior',
      'Caja verde con daño en la parte de arriba',
      'Empaque original sin daños visibles',
      'Caja con cinta reforzada, contenido frágil',
      'Golpe leve en uno de los costados'
    ].freeze

    def call
      employee1
      employee2
      trip
      products
      customers
      recipients
      shipments
      expenses
      tenant_invoices
    end

    private

    def trip
      @trip ||= Trip.create(date: Time.zone.today + 3.days)
    end

    def employee1
      @employee1 ||= begin
        user = User.new(
          name: 'Employee 1',
          email: 'employee1@gmail.com',
          role: USER_EMPLOYEE_ROLE,
          password: '121212',
          password_confirmation: '121212'
        )
        user.user_permissions.create!(name: SHIPMENTS_READ) if user.save
        user
      end
    end

    def employee2
      @employee2 ||= begin
        user = User.new(
          name: 'Employee 2',
          email: 'employee2@gmail.com',
          role: USER_EMPLOYEE_ROLE,
          password: '121212',
          password_confirmation: '121212'
        )
        user.user_permissions.create!(name: SHIPMENTS_READ) if user.save
        user
      end
    end

    def employees
      @employees ||= [employee1, employee2]
    end

    def products
      @products ||= 5.times.map do |i|
        Product.create(name: "Producto Dummy #{i + 1}", price: 50 + (i * 25))
      end
    end

    def customers
      @customers ||= 3.times.map do |i|
        Customer.create(
          name: "Cliente Dummy #{i + 1}",
          phone: "555000000#{i}",
          phone_code: CUSTOMER_MEXICO_PHONE_CODE,
          address: CUSTOMER_ADDRESSES.sample,
          notes: [nil, CUSTOMER_NOTES.sample].sample,
        )
      end
    end

    def recipients
      @recipients ||= 3.times.map do |i|
        Recipient.create(
          name: "Destino Dummy #{i + 1}",
          phone: "555111100#{i}",
          city: 'San Luis Potosi',
          state: 'SAN_LUIS_POTOSÍ',
          delivery_type: RECIPIENTS_DELIVERY_TYPE_AS_PICK_UP,
          pickup_location: "Sucursal Dummy #{i + 1}",
        )
      end
    end

    def sorted_registered_ats
      SHIPMENTS_COUNT.times.map do
        days_ago = rand(DAYS_BEFORE_TRIP_MIN..DAYS_BEFORE_TRIP_MAX)
        (trip.date - days_ago.days).to_time.noon
      end.sort
    end

    def shipments
      @shipments ||= begin
        registered_ats = sorted_registered_ats

        SHIPMENTS_COUNT.times.map do |i|
          customer      = customers.sample
          recipient     = recipients.sample
          user          = employees.sample
          registered_at = registered_ats[i]

          shipment = Shipment.create(
            trip:,
            user:,
            customer:,
            recipient:,
            shipment_number: i + 1,
            status: SHIPMENT_SAVED_STATUS,
            registered_at:,
            customer_name: customer.name,
            customer_phone: customer.phone,
            customer_phone_code: customer.phone_code,
            customer_notes: customer.notes,
            recipient_name: recipient.name,
            recipient_phone: recipient.phone,
            recipient_city: recipient.city,
            recipient_state: recipient.state,
            recipient_zip_code: recipient.zip_code,
            recipient_delivery_type: recipient.delivery_type,
            recipient_home_address: recipient.home_address,
            recipient_pickup_location: recipient.pickup_location,
          )

          create_packages_for(shipment)
          create_payments_for(shipment)
          shipment
        end
      end
    end

    def random_registered_at
      days_ago = rand(DAYS_BEFORE_TRIP_MIN..DAYS_BEFORE_TRIP_MAX)
      (trip.date - days_ago.days).to_time.noon
    end

    def create_packages_for(shipment)
      selected_products       = products.sample(PACKAGES_PER_SHIPMENT)
      no_public_notes_index    = rand(PACKAGES_PER_SHIPMENT)
      no_declaration_index    = rand(PACKAGES_PER_SHIPMENT)
      custom_price_index      = rand(PACKAGES_PER_SHIPMENT)

      selected_products.each_with_index do |product, index|
        shipment.packages.create(
          product:,
          name: product.name,
          price: index == custom_price_index ? product.price + 15 : product.price,
          public_notes: index == no_public_notes_index ? nil : PUBLIC_NOTES.sample,
          declaration: index == no_declaration_index ? nil : DECLARATIONS.sample,
          status: READY_TO_SHIP_STATUS
        )
      end
    end

    def create_payments_for(shipment)
      total_sold      = shipment.packages.sum(&:total_price)
      first_amount    = rand(1..(total_sold - 1))
      second_amount   = total_sold - first_amount
      payment_methods = ALL_PAYMENT_METHODS.sample(2)

      shipment.payments.create(amount: first_amount, payment_method: payment_methods[0])
      shipment.payments.create(amount: second_amount, payment_method: payment_methods[1])
    end

    def expenses
      trip.expenses.create(title: 'Gasolina', amount: '200')
      trip.expenses.create(title: 'Sueldos', amount: '500')
      trip.expenses.create(title: 'Comida', amount: '100')
    end

    def tenant_invoices
      TenantInvoice.create(
        invoice_suite_id: SecureRandom.uuid,
        stripe_invoice_id: SecureRandom.uuid,
        status: TENANT_INVOICE_PAID_STATUS,
        due_date: Date.today,
        description: 'Pago del sistema',
        total_cents: 10000,
        paid_at: Date.today,
        invoice_number: 'INV-001'
      )
    end
  end
end
