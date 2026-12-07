# frozen_string_literal: true

require 'system_helper'

RSpec.describe 'Shipments - Show', type: :system do
  let(:user) { create(:user) }
  let(:user_employee) { create(:user, :as_employee) }
  let(:user_system) { create(:user, :as_system) }
  let!(:trip) { create(:trip) }
  let(:customer) { create(:customer) }
  let(:recipient) { create(:recipient) }
  let(:product) { create(:product) }

  context 'as an unauthenticated user' do
    let(:shipment) { create(:shipment, trip:, user: user_employee) }

    scenario 'I do not have access to shipment_path' do
      visit shipment_path(shipment)
      expect(page).not_to have_content 'Detalles del envio'
    end
  end

  # context 'as an employee without shipments_permission' do
  #   let(:shipment) { create(:shipment, trip:, user: user_employee) }

  #   scenario 'I do not have access to shipment_path' do
  #     sign_in_as(user_employee)
  #     user_employee.user_permissions.find_by(name: SHIPMENTS_READ).destroy

  #     visit shipment_path(shipment)
  #     expect(page).not_to have_content 'Detalles del envio'
  #   end
  # end

  # context 'as owner' do
  #   before do
  #     sign_in_as(user)
  #     visit shipments_path
  #     click_on 'Añadir envio'
  #   end

  #   scenario 'I have access to shipment_path' do
  #     expect(page).to have_content 'Detalles del envio'
  #     expect(page).to have_content 'Envio No. --'
  #     expect(page).to have_content 'Estatus:'
  #     expect(page).to have_content 'Borrador'
  #     expect(page).to have_content "Viaje: #{trip.date_readable}"

  #     within '#customers-container' do
  #       expect(page).to have_content 'Cliente'
  #       expect(page).to have_content 'Pendiente'
  #       expect(page).to have_content 'Persona que realiza el envio'
  #       expect(page).to have_content 'Sin información del cliente'
  #     end

  #     within '#recipients-container' do
  #       expect(page).to have_content 'Destino'
  #       expect(page).to have_content 'Pendiente'
  #       expect(page).to have_content 'Persona que recibe el envio'
  #       expect(page).to have_content 'Sin información del destino'
  #     end

  #     within '#packages-container' do
  #       expect(page).to have_content 'Paquetes'
  #       expect(page).to have_content 'Nombre'
  #       expect(page).to have_content 'Precio'
  #     end

  #     within '#payments-container' do
  #       expect(page).to have_content 'Pagos'
  #     end

  #     expect(page).to have_content 'Cancelar envio'
  #     expect(page).to have_content 'Imprimir recibo'
  #   end

  #   scenario 'I can cancel a shipment' do
  #     expect {
  #       accept_prompt do
  #         find('#cancel-shipment-btn').trigger('click')
  #       end
  #     }.to change { Shipment.count }.by(-1)

  #     expect(page).to have_content 'El envio ha sido cancelado'
  #   end

  #   context 'breadcumb' do
  #     scenario 'I can go back to shipments index page' do
  #       click_on 'Regresar'

  #       expect(page).to have_current_path(shipments_path)
  #     end
  #   end

  #   context 'customer' do
  #     scenario 'I see form errors if fields are empty' do
  #       click_on 'Crear cliente'
  #       click_on 'Guardar'

  #       expect(page).to have_content 'El nombre no debe estar en blanco'
  #       expect(page).to have_content 'La lada no debe estar en blanco'
  #       expect(page).to have_content 'El telefono no debe estar en blanco'
  #     end

  #     scenario 'I see form errors if phone is invalid' do
  #       click_on 'Crear cliente'
  #       fill_in 'shipments_forms_add_customer[phone]', with: '123456789a'

  #       click_on 'Guardar'

  #       expect(page).to have_content 'El telefono debe tener solo números'
  #     end

  #     scenario 'I see form errors if phone length is less than 10 characters' do
  #       click_on 'Crear cliente'
  #       fill_in 'shipments_forms_add_customer[phone]', with: '1234567'

  #       click_on 'Guardar'

  #       expect(page).to have_content 'El telefono debe ser de 10 caracteres'
  #     end

  #     scenario 'I see form errors if phone has been registered' do
  #       customer.reload
  #       shipment = Shipment.last

  #       visit shipment_path(shipment)
  #       click_on 'Crear cliente'
  #       fill_in 'shipments_forms_add_customer[phone]', with: customer.phone

  #       click_on 'Guardar'

  #       expect(page).to have_content 'El telefono ya esta registrado'
  #     end

  #     scenario 'I can create a customer successfully' do
  #       name = 'John Smith'
  #       phone = '1234567890'
  #       phone_code = '+1'

  #       click_on 'Crear cliente'
  #       fill_in 'shipments_forms_add_customer[name]', with: name
  #       fill_in 'shipments_forms_add_customer[phone]', with: phone
  #       select phone_code, from: 'shipments_forms_add_customer[phone_code]'

  #       expect { click_on 'Guardar' }.to change { Customer.count }.by(1)
  #       shipment = Shipment.last

  #       expect(shipment.customer).to be_present
  #       expect(shipment.customer_name).to eql name
  #       expect(shipment.customer_phone).to eql phone
  #       expect(shipment.customer_phone_code).to eql '1'
  #       expect(page).to have_content 'Cliente agregado'
  #     end

  #     describe 'by searching' do
  #       scenario 'I can add a customer by searching by name' do
  #         customer.reload
  #         shipment = Shipment.last

  #         visit shipment_path(shipment)

  #         within '#customers-container' do
  #           click_on 'Buscar'
  #           fill_in 'shipments_forms_search_customer[name]', with: customer.name
  #           click_on 'Buscar cliente'
  #           expect { click_on customer.name }.not_to change { Customer.count }
  #         end

  #         shipment = Shipment.last
  #         expect(shipment.customer).to be_present
  #         expect(shipment.customer_name).to eql customer.name
  #         expect(shipment.customer_phone).to eql customer.phone
  #         expect(shipment.customer_phone_code).to eql customer.phone_code
  #         expect(page).to have_content "NOMBRE: #{shipment.customer_name}"
  #         expect(page).to have_content "TELÉFONO: #{shipment.customer_full_number}"
  #         expect(page).to have_content 'Cliente agregado'
  #       end

  #       scenario 'I can add a customer by searching by phone' do
  #         customer.reload
  #         shipment = Shipment.last

  #         visit shipment_path(shipment)

  #         within '#customers-container' do
  #           click_on 'Buscar'
  #           fill_in 'shipments_forms_search_customer[phone]', with: customer.phone
  #           click_on 'Buscar cliente'
  #           expect { click_on customer.name }.not_to change { Customer.count }
  #         end

  #         shipment = Shipment.last
  #         expect(shipment.customer).to be_present
  #         expect(shipment.customer_name).to eql customer.name
  #         expect(shipment.customer_phone).to eql customer.phone
  #         expect(shipment.customer_phone_code).to eql customer.phone_code
  #         expect(page).to have_content "NOMBRE: #{shipment.customer_name}"
  #         expect(page).to have_content "TELÉFONO: #{shipment.customer_full_number}"
  #         expect(page).to have_content 'Cliente agregado'
  #       end
  #     end
  #   end

  #   context 'recipient' do
  #     scenario 'I see form errors if fields are empty' do
  #       within '#recipients-container' do
  #         click_on 'Crear destino'
  #         find('input[value="Guardar"]').trigger('click')

  #         expect(page).to have_content 'El nombre no debe estar en blanco'
  #         expect(page).to have_content 'La ciudad no debe estar en blanco'
  #         expect(page).to have_content 'El estado no debe estar en blanco'
  #         expect(page).to have_content 'El lugar de entrega no debe estar en blanco'
  #       end
  #     end

  #     scenario 'I see form errors if phone is invalid' do
  #       within '#recipients-container' do
  #         click_on 'Crear destino'
  #         fill_in 'shipments_forms_add_recipient[phone]', with: '123456789a'
  #         find('input[value="Guardar"]').trigger('click')

  #         expect(page).to have_content 'El teléfono debe tener solo números'
  #       end
  #     end

  #     scenario 'I see form errors if phone length is less than 10 characters' do
  #       within '#recipients-container' do
  #         click_on 'Crear destino'
  #         fill_in 'shipments_forms_add_recipient[phone]', with: '123'
  #         find('input[value="Guardar"]').trigger('click')

  #         expect(page).to have_content 'El teléfono debe ser de 10 caracteres'
  #       end
  #     end

  #     scenario 'I see form errors if zip_code and address are blank when delivery type is home' do
  #       within '#recipients-container' do
  #         click_on 'Crear destino'
  #         find('#shipments_forms_add_recipient_delivery_type_home').trigger('click')
  #         find('input[value="Guardar"]').trigger('click')

  #         expect(page).to have_content 'La direccion no debe estar en blanco'
  #         expect(page).to have_content 'El codigo postal no debe estar en blanco'
  #       end
  #     end

  #     scenario 'I see form errors if address are blank when delivery type is puck_up' do
  #       within '#recipients-container' do
  #         click_on 'Crear destino'
  #         find('#shipments_forms_add_recipient_delivery_type_pick_up').trigger('click')
  #         find('input[value="Guardar"]').trigger('click')

  #         expect(page).to have_content 'La direccion no debe estar en blanco'
  #       end
  #     end

  #     scenario 'I can create a recipient successfully when delivery type is home' do
  #       within '#recipients-container' do
  #         name = 'Ana Smith'
  #         phone = '0987654321'
  #         city = 'Puebla'
  #         state = 'Puebla'
  #         zip_code = '12345'
  #         home_address = 'My new address'

  #         click_on 'Crear destino'
  #         fill_in 'shipments_forms_add_recipient[name]', with: name
  #         fill_in 'shipments_forms_add_recipient[phone]', with: phone
  #         fill_in 'shipments_forms_add_recipient[city]', with: city
  #         select state, from: 'shipments_forms_add_recipient[state]'
  #         find('#shipments_forms_add_recipient_delivery_type_home').trigger('click')
  #         fill_in 'shipments_forms_add_recipient[zip_code]', with: zip_code
  #         fill_in 'shipments_forms_add_recipient[home_address]', with: home_address

  #         expect {
  #           find('input[value="Guardar"]').trigger('click')
  #         }.to change { Recipient.count }.by(1)

  #         shipment = Shipment.last
  #         expect(shipment.recipient).to be_present
  #         expect(shipment.recipient_name).to eql name
  #         expect(shipment.recipient_phone).to eql phone
  #         expect(shipment.recipient_city).to eql city
  #         expect(shipment.recipient_state).to eql state.upcase
  #         expect(shipment.recipient_zip_code).to eql zip_code
  #         expect(shipment.recipient_home_address).to eql home_address
  #         expect(shipment.recipient_pickup_location).to eql nil
  #         expect(shipment.recipient_delivery_type).to eql 'home'

  #         expect(page).to have_content 'Destino agregado'
  #         expect(page).to have_content "NOMBRE: #{name}"
  #         expect(page).to have_content "TELÉFONO: #{phone}"
  #         expect(page).to have_content "CIUDAD: #{city}"
  #         expect(page).to have_content "ESTADO: #{state.upcase}"
  #         expect(page).to have_content "CÓDIGO POSTAL: #{zip_code}"
  #         expect(page).to have_content 'DIRECCIÓN DE CASA:'
  #         expect(page).to have_content home_address
  #       end
  #     end

  #     scenario 'I can create a recipient successfully when delivery type is pick_up' do
  #       within '#recipients-container' do
  #         name = 'Ana Smith'
  #         phone = '0987654321'
  #         city = 'Puebla'
  #         state = 'Puebla'
  #         pickup_location = 'My pick up address'

  #         click_on 'Crear destino'
  #         fill_in 'shipments_forms_add_recipient[name]', with: name
  #         fill_in 'shipments_forms_add_recipient[phone]', with: phone
  #         fill_in 'shipments_forms_add_recipient[city]', with: city
  #         select state, from: 'shipments_forms_add_recipient[state]'
  #         find('#shipments_forms_add_recipient_delivery_type_pick_up').trigger('click')
  #         fill_in 'shipments_forms_add_recipient[pickup_location]', with: pickup_location

  #         expect {
  #           find('input[value="Guardar"]').trigger('click')
  #         }.to change { Recipient.count }.by(1)

  #         shipment = Shipment.last
  #         expect(shipment.recipient).to be_present
  #         expect(shipment.recipient_name).to eql name
  #         expect(shipment.recipient_phone).to eql phone
  #         expect(shipment.recipient_city).to eql city
  #         expect(shipment.recipient_state).to eql state.upcase
  #         expect(shipment.recipient_zip_code).to eql nil
  #         expect(shipment.recipient_home_address).to eql nil
  #         expect(shipment.recipient_delivery_type).to eql 'pick_up'
  #         expect(shipment.recipient_pickup_location).to eql pickup_location

  #         expect(page).to have_content 'Destino agregado'
  #         expect(page).to have_content "NOMBRE: #{name}"
  #         expect(page).to have_content "TELÉFONO: #{phone}"
  #         expect(page).to have_content "CIUDAD: #{city}"
  #         expect(page).to have_content "ESTADO: #{state.upcase}"
  #         expect(page).to have_content 'DIRECCIÓN DE OFICINAS:'
  #         expect(page).to have_content pickup_location
  #       end
  #     end

  #     describe 'by searching' do
  #       scenario 'I can add a recipient by searching by name' do
  #         recipient.reload
  #         shipment = Shipment.last

  #         visit shipment_path(shipment)

  #         within '#recipients-container' do
  #           click_on 'Buscar'
  #           fill_in 'shipments_forms_search_recipient[name]', with: recipient.name
  #           find(:link_or_button, 'Buscar destino').trigger('click')
  #           expect {
  #             find(:link_or_button, recipient.name).trigger('click')
  #           }.not_to change { Recipient.count }
  #         end

  #         shipment = Shipment.last
  #         expect(shipment.recipient).to be_present
  #         expect(shipment.recipient_name).to eql recipient.name
  #         expect(shipment.recipient_phone).to eql recipient.phone
  #         expect(shipment.recipient_city).to eql recipient.city
  #         expect(shipment.recipient_state).to eql recipient.state.upcase
  #         expect(shipment.recipient_zip_code).to eql recipient.zip_code
  #         expect(shipment.recipient_home_address).to eql recipient.home_address
  #         expect(shipment.recipient_pickup_location).to eql nil
  #         expect(shipment.recipient_delivery_type).to eql 'home'

  #         expect(page).to have_content 'Destino agregado'
  #         expect(page).to have_content "NOMBRE: #{recipient.name}"
  #         expect(page).to have_content "TELÉFONO: #{recipient.phone}"
  #         expect(page).to have_content "CIUDAD: #{recipient.city}"
  #         expect(page).to have_content "ESTADO: #{recipient.state.upcase}"
  #         expect(page).to have_content "CÓDIGO POSTAL: #{recipient.zip_code}"
  #         expect(page).to have_content 'DIRECCIÓN DE CASA:'
  #         expect(page).to have_content recipient.home_address
  #       end

  #       scenario 'I can add a recipient by searching by phone' do
  #         recipient.reload
  #         shipment = Shipment.last

  #         visit shipment_path(shipment)

  #         within '#recipients-container' do
  #           click_on 'Buscar'
  #           fill_in 'shipments_forms_search_recipient[phone]', with: recipient.phone
  #           find(:link_or_button, 'Buscar destino').trigger('click')
  #           expect {
  #             find(:link_or_button, recipient.name).trigger('click')
  #           }.not_to change { Recipient.count }
  #         end

  #         shipment = Shipment.last
  #         expect(shipment.recipient).to be_present
  #         expect(shipment.recipient_name).to eql recipient.name
  #         expect(shipment.recipient_phone).to eql recipient.phone
  #         expect(shipment.recipient_city).to eql recipient.city
  #         expect(shipment.recipient_state).to eql recipient.state.upcase
  #         expect(shipment.recipient_zip_code).to eql recipient.zip_code
  #         expect(shipment.recipient_home_address).to eql recipient.home_address
  #         expect(shipment.recipient_pickup_location).to eql nil
  #         expect(shipment.recipient_delivery_type).to eql 'home'

  #         expect(page).to have_content 'Destino agregado'
  #         expect(page).to have_content "NOMBRE: #{recipient.name}"
  #         expect(page).to have_content "TELÉFONO: #{recipient.phone}"
  #         expect(page).to have_content "CIUDAD: #{recipient.city}"
  #         expect(page).to have_content "ESTADO: #{recipient.state.upcase}"
  #         expect(page).to have_content "CÓDIGO POSTAL: #{recipient.zip_code}"
  #         expect(page).to have_content 'DIRECCIÓN DE CASA:'
  #         expect(page).to have_content recipient.home_address
  #       end

  #       scenario 'I can add a recipient by searching by zip_code' do
  #         recipient.reload
  #         shipment = Shipment.last

  #         visit shipment_path(shipment)

  #         within '#recipients-container' do
  #           click_on 'Buscar'
  #           fill_in 'shipments_forms_search_recipient[zip_code]', with: recipient.zip_code
  #           find(:link_or_button, 'Buscar destino').trigger('click')
  #           expect {
  #             find(:link_or_button, recipient.name).trigger('click')
  #           }.not_to change { Recipient.count }
  #         end

  #         shipment = Shipment.last
  #         expect(shipment.recipient).to be_present
  #         expect(shipment.recipient_name).to eql recipient.name
  #         expect(shipment.recipient_phone).to eql recipient.phone
  #         expect(shipment.recipient_city).to eql recipient.city
  #         expect(shipment.recipient_state).to eql recipient.state.upcase
  #         expect(shipment.recipient_zip_code).to eql recipient.zip_code
  #         expect(shipment.recipient_home_address).to eql recipient.home_address
  #         expect(shipment.recipient_pickup_location).to eql nil
  #         expect(shipment.recipient_delivery_type).to eql 'home'

  #         expect(page).to have_content 'Destino agregado'
  #         expect(page).to have_content "NOMBRE: #{recipient.name}"
  #         expect(page).to have_content "TELÉFONO: #{recipient.phone}"
  #         expect(page).to have_content "CIUDAD: #{recipient.city}"
  #         expect(page).to have_content "ESTADO: #{recipient.state.upcase}"
  #         expect(page).to have_content "CÓDIGO POSTAL: #{recipient.zip_code}"
  #         expect(page).to have_content 'DIRECCIÓN DE CASA:'
  #         expect(page).to have_content recipient.home_address
  #       end
  #     end
  #   end

  #   context 'packages' do
  #     before do
  #       click_on '+ Añadir paquete'
  #     end

  #     scenario 'I see add packages form' do
  #       expect(page).to have_content 'Agregar paquete'
  #       expect(page).to have_content 'Ingresa el paquete a agregar al envio'
  #       expect(page).to have_content 'Producto'
  #       expect(page).to have_content 'Precio personalizado (opcional)'
  #       expect(page).to have_content 'El precio colocado sustituirá el precio guardado del producto'
  #       expect(page).to have_content 'Notas'
  #     end

  #     scenario 'I can close add package modal' do
  #       expect(page).to have_content 'Ingresa el paquete a agregar al envio'
  #       page.find('#close-modal').click
  #       expect(page).not_to have_content 'Ingresa el paquete a agregar al envio'
  #     end

  #     scenario 'I see form errors when fields are empty' do
  #       click_on 'Guardar'
  #       expect(page).to have_content 'El producto no debe estar en blanco'
  #     end

  #     scenario 'I see form errors if price is less than 0' do
  #       fill_in 'packages_forms_create_package[price]', with: -1
  #       click_on 'Guardar'

  #       expect(page).to have_content 'El precio debe ser mayor a 0'
  #     end

  #     scenario 'I can add a package successfully' do
  #       product.reload
  #       shipment = Shipment.last

  #       visit shipment_path(shipment)
  #       click_on '+ Añadir paquete'
  #       select product.name, from: 'packages_forms_create_package[product_id]'

  #       expect { click_on 'Guardar' }.to change { shipment.packages.count }.by(1)
  #       package = shipment.packages.last

  #       expect(package.name).to eql product.name
  #       expect(package.price).to eql product.price
  #       expect(package.status).to eql IN_PREPARATION_STATUS
  #       expect(package.notes).to be_nil
  #       expect(package.product_id).to eql product.id
  #       expect(package.tracking_number).to be_nil
  #       expect(package.carrier).to be_nil

  #       within '#packages-container' do
  #         expect(page).to have_content package.name
  #         expect(page).to have_content package.price
  #       end
  #     end

  #     scenario 'I can edit a package successfully' do
  #       product.reload
  #       product2 = create(:product, name: 'Cellphone')
  #       shipment = Shipment.last

  #       visit shipment_path(shipment)
  #       click_on '+ Añadir paquete'
  #       select product.name, from: 'packages_forms_create_package[product_id]'
  #       click_on 'Guardar'
  #       page.find('#close-modal').click

  #       package = shipment.packages.last

  #       expect(package.name).to eql product.name
  #       expect(package.price).to eql product.price

  #       within '#packages-container' do
  #         find("#edit-package-#{package.id}").trigger('click')
  #       end

  #       within '#modal-section' do
  #         expect(page).to have_content 'Editar paquete'
  #         expect(page).to have_content 'Ingresa la información a actualizar'
  #         select product2.name, from: 'packages_forms_update_package[product_id]'
  #         fill_in 'packages_forms_update_package[price]', with: 550.0
  #         click_on 'Guardar'
  #       end

  #       package = shipment.packages.last

  #       expect(package.name).not_to eql product.name
  #       expect(package.price).not_to eql product.price
  #       expect(package.name).to eql product2.name
  #       expect(package.price).to eql 550.0
  #     end

  #     scenario 'I can delete a package successfully' do
  #       product.reload
  #       shipment = Shipment.last

  #       visit shipment_path(shipment)
  #       click_on '+ Añadir paquete'
  #       select product.name, from: 'packages_forms_create_package[product_id]'
  #       click_on 'Guardar'
  #       page.find('#close-modal').click
  #       package = Package.last
  #       expect(Package.count).to eql 1

  #       within '#packages-container' do
  #         accept_prompt do
  #           find("#delete-package-#{package.id}").trigger('click')
  #         end
  #       end

  #       expect(Package.count).to eql 0
  #     end

  #     scenario 'I can add a package successfull with custom price and notes' do
  #       product.reload
  #       shipment = Shipment.last
  #       notes = 'Some dummy notes'
  #       price = 400.0

  #       visit shipment_path(shipment)
  #       click_on '+ Añadir paquete'
  #       select product.name, from: 'packages_forms_create_package[product_id]'
  #       fill_in 'packages_forms_create_package[price]', with: price
  #       fill_in 'packages_forms_create_package[notes]', with: notes

  #       expect { click_on 'Guardar' }.to change { shipment.packages.count }.by(1)
  #       package = shipment.packages.last

  #       expect(package.name).to eql product.name
  #       expect(package.price).to eql price
  #       expect(package.status).to eql IN_PREPARATION_STATUS
  #       expect(package.notes).to eql notes
  #       expect(package.product_id).to eql product.id
  #       expect(package.tracking_number).to be_nil
  #       expect(package.carrier).to be_nil

  #       within '#packages-container' do
  #         expect(page).to have_content package.name
  #         expect(page).to have_content price
  #       end
  #     end
  #   end

  #   context 'payments' do
  #     before do
  #       shipment = Shipment.last
  #       create(:package, shipment:)
  #       visit shipment_path(shipment)
  #       find(:link_or_button, '+ Añadir pago').trigger('click')
  #     end

  #     scenario 'I see add payment form' do
  #       within '#modal-section' do
  #         expect(page).to have_content 'Agregar pago'
  #         expect(page).to have_content 'Ingresa el monto y el método de pago'
  #         expect(page).to have_content "Monto total restante a pagar: $#{product.price}USD"
  #         expect(page).to have_content 'Cantidad'
  #         expect(page).to have_content 'Método de pago:'
  #       end
  #     end

  #     scenario 'I see form errors when fields are empty' do
  #       within '#modal-section' do
  #         click_on 'Guardar'
  #         expect(page).to have_content 'La cantidad no debe estar en blanco'
  #         expect(page).to have_content 'El método de pago no debe estar en blanco'
  #       end
  #     end

  #     scenario 'I see form errors if amount is less than 0' do
  #       within '#modal-section' do
  #         fill_in 'payments_forms_create_payment[amount]', with: -1
  #         click_on 'Guardar'
  #         expect(page).to have_content 'La cantidad debe ser mayor a 0'
  #       end
  #     end

  #     scenario 'I see form errors if amount is greater than product price' do
  #       within '#modal-section' do
  #         fill_in 'payments_forms_create_payment[amount]', with: product.price + 100
  #         click_on 'Guardar'
  #         expect(page).to have_content 'La cantidad es mayor al monto pendiente por pagar'
  #       end
  #     end

  #     scenario 'I can add a payment sucessfully' do
  #       within '#modal-section' do
  #         fill_in 'payments_forms_create_payment[amount]', with: product.price
  #         select 'Zelle', from: 'payments_forms_create_payment[payment_method]'
  #         expect { click_on 'Guardar' }.to change { Payment.count }.by(1)
  #         expect(page).to have_content 'PAGO COMPLETADO'
  #       end

  #       within '#payments-container' do
  #         expect(page).to have_content "$100.00 USD"
  #         expect(page).to have_content "ZELLE"
  #       end
  #     end

  #     scenario 'I can delete a payment' do
  #       within '#modal-section' do
  #         fill_in 'payments_forms_create_payment[amount]', with: product.price
  #         select 'Zelle', from: 'payments_forms_create_payment[payment_method]'
  #         click_on 'Guardar'
  #         page.find('#close-modal').click
  #       end

  #       payment = Payment.last
  #       expect(Payment.count).to eql 1

  #       accept_prompt do
  #         find("#delete-payment-#{payment.id}").trigger('click')
  #       end

  #       expect(Payment.count).to eql 0
  #     end
  #   end

  #   context 'shipment number' do
  #     scenario 'I assign shipment number after adding requirements to shipment' do
  #       product.reload
  #       customer.reload
  #       recipient.reload
  #       shipment = Shipment.last
  #       visit shipment_path(shipment)

  #       within '#customers-container' do
  #         click_on 'Buscar'
  #         click_on 'Buscar cliente'
  #         click_on customer.name
  #       end

  #       within '#recipients-container' do
  #         click_on 'Buscar'
  #         find(:link_or_button, 'Buscar destino').trigger('click')
  #         find(:link_or_button, recipient.name).trigger('click')
  #       end

  #       within '#packages-container' do
  #         find(:link_or_button, '+ Añadir paquete').trigger('click')
  #       end

  #       within '#modal-section' do
  #         select product.name, from: 'packages_forms_create_package[product_id]'
  #         click_on 'Guardar'
  #         page.find('#close-modal').click
  #       end

  #       within '#payments-container' do
  #         find(:link_or_button, '+ Añadir pago').trigger('click')
  #       end

  #       within '#modal-section' do
  #         fill_in 'payments_forms_create_payment[amount]', with: product.price
  #         select 'Tarjeta', from: 'payments_forms_create_payment[payment_method]'
  #         click_on 'Guardar'
  #         page.find('#close-modal').click
  #       end

  #       shipment.reload

  #       expect(shipment.customer).to be_present
  #       expect(shipment.recipient).to be_present
  #       expect(shipment.packages).to be_present
  #       expect(shipment.payments).to be_present
  #       expect(shipment.shipment_number).to be_nil
  #       expect(shipment.status).to eql SHIPMENT_DRAFT_STATUS

  #       shipment.packages.each do |package|
  #         expect(package.status).to eql IN_PREPARATION_STATUS
  #       end

  #       find('#ready-to-save-btn').trigger('click')

  #       shipment.reload

  #       expect(shipment.shipment_number).not_to be_nil
  #       expect(shipment.shipment_number).to eql 1
  #       expect(shipment.status).to eql SHIPMENT_SAVED_STATUS

  #       shipment.packages.each do |package|
  #         expect(package.status).to eql READY_TO_SHIP_STATUS
  #       end

  #       expect(page).to have_content 'El número de envio ha sido agregado exitosamente'
  #     end

  #     scenario 'I can edit and save the shipment again without changing the shipment number' do
  #       product.reload
  #       customer.reload
  #       recipient.reload
  #       shipment = Shipment.last
  #       visit shipment_path(shipment)

  #       within '#customers-container' do
  #         click_on 'Buscar'
  #         click_on 'Buscar cliente'
  #         click_on customer.name
  #       end

  #       within '#recipients-container' do
  #         click_on 'Buscar'
  #         find(:link_or_button, 'Buscar destino').trigger('click')
  #         find(:link_or_button, recipient.name).trigger('click')
  #       end

  #       within '#packages-container' do
  #         find(:link_or_button, '+ Añadir paquete').trigger('click')
  #       end

  #       within '#modal-section' do
  #         select product.name, from: 'packages_forms_create_package[product_id]'
  #         click_on 'Guardar'
  #         page.find('#close-modal').click
  #       end

  #       within '#payments-container' do
  #         find(:link_or_button, '+ Añadir pago').trigger('click')
  #       end

  #       within '#modal-section' do
  #         fill_in 'payments_forms_create_payment[amount]', with: product.price
  #         select 'Tarjeta', from: 'payments_forms_create_payment[payment_method]'
  #         click_on 'Guardar'
  #         page.find('#close-modal').click
  #       end

  #       shipment_number = 1

  #       find('#ready-to-save-btn').trigger('click')
  #       shipment.reload
  #       expect(shipment.status).to eql SHIPMENT_SAVED_STATUS
  #       expect(shipment.shipment_number).to eql shipment_number

  #       accept_prompt do
  #         find('#back-to-edit-shipment').trigger('click')
  #       end
  #       shipment.reload
  #       expect(shipment.status).to eql SHIPMENT_EDITABLE_STATUS
  #       expect(shipment.shipment_number).to eql shipment_number

  #       find('#save-shipment').trigger('click')
  #       shipment.reload
  #       expect(shipment.status).to eql SHIPMENT_SAVED_STATUS
  #       expect(shipment.shipment_number).to eql shipment_number
  #     end
  #   end
  # end

  # context 'as employee' do
  #   before do
  #     sign_in_as(user_employee)
  #     visit shipments_path
  #     click_on 'Añadir envio'
  #   end

  #   scenario 'I have access to shipment_path' do
  #     expect(page).to have_content 'Detalles del envio'
  #     expect(page).to have_content 'Envio No. --'
  #     expect(page).to have_content 'Estatus:'
  #     expect(page).to have_content 'Borrador'
  #     expect(page).to have_content "Viaje: #{trip.date_readable}"

  #     within '#customers-container' do
  #       expect(page).to have_content 'Cliente'
  #       expect(page).to have_content 'Pendiente'
  #       expect(page).to have_content 'Persona que realiza el envio'
  #       expect(page).to have_content 'Sin información del cliente'
  #     end

  #     within '#recipients-container' do
  #       expect(page).to have_content 'Destino'
  #       expect(page).to have_content 'Pendiente'
  #       expect(page).to have_content 'Persona que recibe el envio'
  #       expect(page).to have_content 'Sin información del destino'
  #     end

  #     within '#packages-container' do
  #       expect(page).to have_content 'Paquetes'
  #       expect(page).to have_content 'Nombre'
  #       expect(page).to have_content 'Precio'
  #     end

  #     within '#payments-container' do
  #       expect(page).to have_content 'Pagos'
  #     end

  #     expect(page).to have_content 'Cancelar envio'
  #     expect(page).to have_content 'Imprimir recibo'
  #   end

  #   scenario 'I can cancel a shipment' do
  #     expect {
  #       accept_prompt do
  #         find('#cancel-shipment-btn').trigger('click')
  #       end
  #     }.to change { Shipment.count }.by(-1)

  #     expect(page).to have_content 'El envio ha sido cancelado'
  #   end

  #   context 'breadcumb' do
  #     scenario 'I can go back to shipments index page' do
  #       click_on 'Regresar'

  #       expect(page).to have_current_path(shipments_path)
  #     end
  #   end

  #   context 'customer' do
  #     scenario 'I see form errors if fields are empty' do
  #       click_on 'Crear cliente'
  #       click_on 'Guardar'

  #       expect(page).to have_content 'El nombre no debe estar en blanco'
  #       expect(page).to have_content 'La lada no debe estar en blanco'
  #       expect(page).to have_content 'El telefono no debe estar en blanco'
  #     end

  #     scenario 'I see form errors if phone is invalid' do
  #       click_on 'Crear cliente'
  #       fill_in 'shipments_forms_add_customer[phone]', with: '123456789a'

  #       click_on 'Guardar'

  #       expect(page).to have_content 'El telefono debe tener solo números'
  #     end

  #     scenario 'I see form errors if phone length is less than 10 characters' do
  #       click_on 'Crear cliente'
  #       fill_in 'shipments_forms_add_customer[phone]', with: '1234567'

  #       click_on 'Guardar'

  #       expect(page).to have_content 'El telefono debe ser de 10 caracteres'
  #     end

  #     scenario 'I see form errors if phone has been registered' do
  #       customer.reload
  #       shipment = Shipment.last

  #       visit shipment_path(shipment)
  #       click_on 'Crear cliente'
  #       fill_in 'shipments_forms_add_customer[phone]', with: customer.phone

  #       click_on 'Guardar'

  #       expect(page).to have_content 'El telefono ya esta registrado'
  #     end

  #     scenario 'I can create a customer successfully' do
  #       name = 'John Smith'
  #       phone = '1234567890'
  #       phone_code = '+1'

  #       click_on 'Crear cliente'
  #       fill_in 'shipments_forms_add_customer[name]', with: name
  #       fill_in 'shipments_forms_add_customer[phone]', with: phone
  #       select phone_code, from: 'shipments_forms_add_customer[phone_code]'

  #       expect { click_on 'Guardar' }.to change { Customer.count }.by(1)
  #       shipment = Shipment.last

  #       expect(shipment.customer).to be_present
  #       expect(shipment.customer_name).to eql name
  #       expect(shipment.customer_phone).to eql phone
  #       expect(shipment.customer_phone_code).to eql '1'
  #       expect(page).to have_content 'Cliente agregado'
  #     end

  #     describe 'by searching' do
  #       scenario 'I can add a customer by searching by name' do
  #         customer.reload
  #         shipment = Shipment.last

  #         visit shipment_path(shipment)

  #         within '#customers-container' do
  #           click_on 'Buscar'
  #           fill_in 'shipments_forms_search_customer[name]', with: customer.name
  #           click_on 'Buscar cliente'
  #           expect { click_on customer.name }.not_to change { Customer.count }
  #         end

  #         shipment = Shipment.last
  #         expect(shipment.customer).to be_present
  #         expect(shipment.customer_name).to eql customer.name
  #         expect(shipment.customer_phone).to eql customer.phone
  #         expect(shipment.customer_phone_code).to eql customer.phone_code
  #         expect(page).to have_content "NOMBRE: #{shipment.customer_name}"
  #         expect(page).to have_content "TELÉFONO: #{shipment.customer_full_number}"
  #         expect(page).to have_content 'Cliente agregado'
  #       end

  #       scenario 'I can add a customer by searching by phone' do
  #         customer.reload
  #         shipment = Shipment.last

  #         visit shipment_path(shipment)

  #         within '#customers-container' do
  #           click_on 'Buscar'
  #           fill_in 'shipments_forms_search_customer[phone]', with: customer.phone
  #           click_on 'Buscar cliente'
  #           expect { click_on customer.name }.not_to change { Customer.count }
  #         end

  #         shipment = Shipment.last
  #         expect(shipment.customer).to be_present
  #         expect(shipment.customer_name).to eql customer.name
  #         expect(shipment.customer_phone).to eql customer.phone
  #         expect(shipment.customer_phone_code).to eql customer.phone_code
  #         expect(page).to have_content "NOMBRE: #{shipment.customer_name}"
  #         expect(page).to have_content "TELÉFONO: #{shipment.customer_full_number}"
  #         expect(page).to have_content 'Cliente agregado'
  #       end
  #     end
  #   end

  #   context 'recipient' do
  #     scenario 'I see form errors if fields are empty' do
  #       within '#recipients-container' do
  #         click_on 'Crear destino'
  #         find('input[value="Guardar"]').trigger('click')

  #         expect(page).to have_content 'El nombre no debe estar en blanco'
  #         expect(page).to have_content 'La ciudad no debe estar en blanco'
  #         expect(page).to have_content 'El estado no debe estar en blanco'
  #         expect(page).to have_content 'El lugar de entrega no debe estar en blanco'
  #       end
  #     end

  #     scenario 'I see form errors if phone is invalid' do
  #       within '#recipients-container' do
  #         click_on 'Crear destino'
  #         fill_in 'shipments_forms_add_recipient[phone]', with: '123456789a'
  #         find('input[value="Guardar"]').trigger('click')

  #         expect(page).to have_content 'El teléfono debe tener solo números'
  #       end
  #     end

  #     scenario 'I see form errors if phone length is less than 10 characters' do
  #       within '#recipients-container' do
  #         click_on 'Crear destino'
  #         fill_in 'shipments_forms_add_recipient[phone]', with: '123'
  #         find('input[value="Guardar"]').trigger('click')

  #         expect(page).to have_content 'El teléfono debe ser de 10 caracteres'
  #       end
  #     end

  #     scenario 'I see form errors if zip_code and address are blank when delivery type is home' do
  #       within '#recipients-container' do
  #         click_on 'Crear destino'
  #         find('#shipments_forms_add_recipient_delivery_type_home').trigger('click')
  #         find('input[value="Guardar"]').trigger('click')

  #         expect(page).to have_content 'La direccion no debe estar en blanco'
  #         expect(page).to have_content 'El codigo postal no debe estar en blanco'
  #       end
  #     end

  #     scenario 'I see form errors if address are blank when delivery type is puck_up' do
  #       within '#recipients-container' do
  #         click_on 'Crear destino'
  #         find('#shipments_forms_add_recipient_delivery_type_pick_up').trigger('click')
  #         find('input[value="Guardar"]').trigger('click')

  #         expect(page).to have_content 'La direccion no debe estar en blanco'
  #       end
  #     end

  #     scenario 'I can create a recipient successfully when delivery type is home' do
  #       within '#recipients-container' do
  #         name = 'Ana Smith'
  #         phone = '0987654321'
  #         city = 'Puebla'
  #         state = 'Puebla'
  #         zip_code = '12345'
  #         home_address = 'My new address'

  #         click_on 'Crear destino'
  #         fill_in 'shipments_forms_add_recipient[name]', with: name
  #         fill_in 'shipments_forms_add_recipient[phone]', with: phone
  #         fill_in 'shipments_forms_add_recipient[city]', with: city
  #         select state, from: 'shipments_forms_add_recipient[state]'
  #         find('#shipments_forms_add_recipient_delivery_type_home').trigger('click')
  #         fill_in 'shipments_forms_add_recipient[zip_code]', with: zip_code
  #         fill_in 'shipments_forms_add_recipient[home_address]', with: home_address

  #         expect {
  #           find('input[value="Guardar"]').trigger('click')
  #         }.to change { Recipient.count }.by(1)

  #         shipment = Shipment.last
  #         expect(shipment.recipient).to be_present
  #         expect(shipment.recipient_name).to eql name
  #         expect(shipment.recipient_phone).to eql phone
  #         expect(shipment.recipient_city).to eql city
  #         expect(shipment.recipient_state).to eql state.upcase
  #         expect(shipment.recipient_zip_code).to eql zip_code
  #         expect(shipment.recipient_home_address).to eql home_address
  #         expect(shipment.recipient_pickup_location).to eql nil
  #         expect(shipment.recipient_delivery_type).to eql 'home'

  #         expect(page).to have_content 'Destino agregado'
  #         expect(page).to have_content "NOMBRE: #{name}"
  #         expect(page).to have_content "TELÉFONO: #{phone}"
  #         expect(page).to have_content "CIUDAD: #{city}"
  #         expect(page).to have_content "ESTADO: #{state.upcase}"
  #         expect(page).to have_content "CÓDIGO POSTAL: #{zip_code}"
  #         expect(page).to have_content 'DIRECCIÓN DE CASA:'
  #         expect(page).to have_content home_address
  #       end
  #     end

  #     scenario 'I can create a recipient successfully when delivery type is pick_up' do
  #       within '#recipients-container' do
  #         name = 'Ana Smith'
  #         phone = '0987654321'
  #         city = 'Puebla'
  #         state = 'Puebla'
  #         pickup_location = 'My pick up address'

  #         click_on 'Crear destino'
  #         fill_in 'shipments_forms_add_recipient[name]', with: name
  #         fill_in 'shipments_forms_add_recipient[phone]', with: phone
  #         fill_in 'shipments_forms_add_recipient[city]', with: city
  #         select state, from: 'shipments_forms_add_recipient[state]'
  #         find('#shipments_forms_add_recipient_delivery_type_pick_up').trigger('click')
  #         fill_in 'shipments_forms_add_recipient[pickup_location]', with: pickup_location

  #         expect {
  #           find('input[value="Guardar"]').trigger('click')
  #         }.to change { Recipient.count }.by(1)

  #         shipment = Shipment.last
  #         expect(shipment.recipient).to be_present
  #         expect(shipment.recipient_name).to eql name
  #         expect(shipment.recipient_phone).to eql phone
  #         expect(shipment.recipient_city).to eql city
  #         expect(shipment.recipient_state).to eql state.upcase
  #         expect(shipment.recipient_zip_code).to eql nil
  #         expect(shipment.recipient_home_address).to eql nil
  #         expect(shipment.recipient_delivery_type).to eql 'pick_up'
  #         expect(shipment.recipient_pickup_location).to eql pickup_location

  #         expect(page).to have_content 'Destino agregado'
  #         expect(page).to have_content "NOMBRE: #{name}"
  #         expect(page).to have_content "TELÉFONO: #{phone}"
  #         expect(page).to have_content "CIUDAD: #{city}"
  #         expect(page).to have_content "ESTADO: #{state.upcase}"
  #         expect(page).to have_content 'DIRECCIÓN DE OFICINAS:'
  #         expect(page).to have_content pickup_location
  #       end
  #     end

  #     describe 'by searching' do
  #       scenario 'I can add a recipient by searching by name' do
  #         recipient.reload
  #         shipment = Shipment.last

  #         visit shipment_path(shipment)

  #         within '#recipients-container' do
  #           click_on 'Buscar'
  #           fill_in 'shipments_forms_search_recipient[name]', with: recipient.name
  #           find(:link_or_button, 'Buscar destino').trigger('click')
  #           expect {
  #             find(:link_or_button, recipient.name).trigger('click')
  #           }.not_to change { Recipient.count }
  #         end

  #         shipment = Shipment.last
  #         expect(shipment.recipient).to be_present
  #         expect(shipment.recipient_name).to eql recipient.name
  #         expect(shipment.recipient_phone).to eql recipient.phone
  #         expect(shipment.recipient_city).to eql recipient.city
  #         expect(shipment.recipient_state).to eql recipient.state.upcase
  #         expect(shipment.recipient_zip_code).to eql recipient.zip_code
  #         expect(shipment.recipient_home_address).to eql recipient.home_address
  #         expect(shipment.recipient_pickup_location).to eql nil
  #         expect(shipment.recipient_delivery_type).to eql 'home'

  #         expect(page).to have_content 'Destino agregado'
  #         expect(page).to have_content "NOMBRE: #{recipient.name}"
  #         expect(page).to have_content "TELÉFONO: #{recipient.phone}"
  #         expect(page).to have_content "CIUDAD: #{recipient.city}"
  #         expect(page).to have_content "ESTADO: #{recipient.state.upcase}"
  #         expect(page).to have_content "CÓDIGO POSTAL: #{recipient.zip_code}"
  #         expect(page).to have_content 'DIRECCIÓN DE CASA:'
  #         expect(page).to have_content recipient.home_address
  #       end

  #       scenario 'I can add a recipient by searching by phone' do
  #         recipient.reload
  #         shipment = Shipment.last

  #         visit shipment_path(shipment)

  #         within '#recipients-container' do
  #           click_on 'Buscar'
  #           fill_in 'shipments_forms_search_recipient[phone]', with: recipient.phone
  #           find(:link_or_button, 'Buscar destino').trigger('click')
  #           expect {
  #             find(:link_or_button, recipient.name).trigger('click')
  #           }.not_to change { Recipient.count }
  #         end

  #         shipment = Shipment.last
  #         expect(shipment.recipient).to be_present
  #         expect(shipment.recipient_name).to eql recipient.name
  #         expect(shipment.recipient_phone).to eql recipient.phone
  #         expect(shipment.recipient_city).to eql recipient.city
  #         expect(shipment.recipient_state).to eql recipient.state.upcase
  #         expect(shipment.recipient_zip_code).to eql recipient.zip_code
  #         expect(shipment.recipient_home_address).to eql recipient.home_address
  #         expect(shipment.recipient_pickup_location).to eql nil
  #         expect(shipment.recipient_delivery_type).to eql 'home'

  #         expect(page).to have_content 'Destino agregado'
  #         expect(page).to have_content "NOMBRE: #{recipient.name}"
  #         expect(page).to have_content "TELÉFONO: #{recipient.phone}"
  #         expect(page).to have_content "CIUDAD: #{recipient.city}"
  #         expect(page).to have_content "ESTADO: #{recipient.state.upcase}"
  #         expect(page).to have_content "CÓDIGO POSTAL: #{recipient.zip_code}"
  #         expect(page).to have_content 'DIRECCIÓN DE CASA:'
  #         expect(page).to have_content recipient.home_address
  #       end

  #       scenario 'I can add a recipient by searching by zip_code' do
  #         recipient.reload
  #         shipment = Shipment.last

  #         visit shipment_path(shipment)

  #         within '#recipients-container' do
  #           click_on 'Buscar'
  #           fill_in 'shipments_forms_search_recipient[zip_code]', with: recipient.zip_code
  #           find(:link_or_button, 'Buscar destino').trigger('click')
  #           expect {
  #             find(:link_or_button, recipient.name).trigger('click')
  #           }.not_to change { Recipient.count }
  #         end

  #         shipment = Shipment.last
  #         expect(shipment.recipient).to be_present
  #         expect(shipment.recipient_name).to eql recipient.name
  #         expect(shipment.recipient_phone).to eql recipient.phone
  #         expect(shipment.recipient_city).to eql recipient.city
  #         expect(shipment.recipient_state).to eql recipient.state.upcase
  #         expect(shipment.recipient_zip_code).to eql recipient.zip_code
  #         expect(shipment.recipient_home_address).to eql recipient.home_address
  #         expect(shipment.recipient_pickup_location).to eql nil
  #         expect(shipment.recipient_delivery_type).to eql 'home'

  #         expect(page).to have_content 'Destino agregado'
  #         expect(page).to have_content "NOMBRE: #{recipient.name}"
  #         expect(page).to have_content "TELÉFONO: #{recipient.phone}"
  #         expect(page).to have_content "CIUDAD: #{recipient.city}"
  #         expect(page).to have_content "ESTADO: #{recipient.state.upcase}"
  #         expect(page).to have_content "CÓDIGO POSTAL: #{recipient.zip_code}"
  #         expect(page).to have_content 'DIRECCIÓN DE CASA:'
  #         expect(page).to have_content recipient.home_address
  #       end
  #     end
  #   end

  #   context 'packages' do
  #     before do
  #       click_on '+ Añadir paquete'
  #     end

  #     scenario 'I see add packages form' do
  #       expect(page).to have_content 'Agregar paquete'
  #       expect(page).to have_content 'Ingresa el paquete a agregar al envio'
  #       expect(page).to have_content 'Producto'
  #       expect(page).to have_content 'Precio personalizado (opcional)'
  #       expect(page).to have_content 'El precio colocado sustituirá el precio guardado del producto'
  #       expect(page).to have_content 'Notas'
  #     end

  #     scenario 'I can close add package modal' do
  #       expect(page).to have_content 'Ingresa el paquete a agregar al envio'
  #       page.find('#close-modal').click
  #       expect(page).not_to have_content 'Ingresa el paquete a agregar al envio'
  #     end

  #     scenario 'I see form errors when fields are empty' do
  #       click_on 'Guardar'
  #       expect(page).to have_content 'El producto no debe estar en blanco'
  #     end

  #     scenario 'I see form errors if price is less than 0' do
  #       fill_in 'packages_forms_create_package[price]', with: -1
  #       click_on 'Guardar'

  #       expect(page).to have_content 'El precio debe ser mayor a 0'
  #     end

  #     scenario 'I can add a package successfully' do
  #       product.reload
  #       shipment = Shipment.last

  #       visit shipment_path(shipment)
  #       click_on '+ Añadir paquete'
  #       select product.name, from: 'packages_forms_create_package[product_id]'

  #       expect { click_on 'Guardar' }.to change { shipment.packages.count }.by(1)
  #       package = shipment.packages.last

  #       expect(package.name).to eql product.name
  #       expect(package.price).to eql product.price
  #       expect(package.status).to eql IN_PREPARATION_STATUS
  #       expect(package.notes).to be_nil
  #       expect(package.product_id).to eql product.id
  #       expect(package.tracking_number).to be_nil
  #       expect(package.carrier).to be_nil

  #       within '#packages-container' do
  #         expect(page).to have_content package.name
  #         expect(page).to have_content package.price
  #       end
  #     end

  #     scenario 'I can edit a package successfully' do
  #       product.reload
  #       product2 = create(:product, name: 'Cellphone')
  #       shipment = Shipment.last

  #       visit shipment_path(shipment)
  #       click_on '+ Añadir paquete'
  #       select product.name, from: 'packages_forms_create_package[product_id]'
  #       click_on 'Guardar'
  #       page.find('#close-modal').click

  #       package = shipment.packages.last

  #       expect(package.name).to eql product.name
  #       expect(package.price).to eql product.price

  #       within '#packages-container' do
  #         find("#edit-package-#{package.id}").trigger('click')
  #       end

  #       within '#modal-section' do
  #         expect(page).to have_content 'Editar paquete'
  #         expect(page).to have_content 'Ingresa la información a actualizar'
  #         select product2.name, from: 'packages_forms_update_package[product_id]'
  #         fill_in 'packages_forms_update_package[price]', with: 550.0
  #         click_on 'Guardar'
  #       end

  #       package = shipment.packages.last

  #       expect(package.name).not_to eql product.name
  #       expect(package.price).not_to eql product.price
  #       expect(package.name).to eql product2.name
  #       expect(package.price).to eql 550.0
  #     end

  #     scenario 'I can delete a package successfully' do
  #       product.reload
  #       shipment = Shipment.last

  #       visit shipment_path(shipment)
  #       click_on '+ Añadir paquete'
  #       select product.name, from: 'packages_forms_create_package[product_id]'
  #       click_on 'Guardar'
  #       page.find('#close-modal').click
  #       package = Package.last
  #       expect(Package.count).to eql 1

  #       within '#packages-container' do
  #         accept_prompt do
  #           find("#delete-package-#{package.id}").trigger('click')
  #         end
  #       end

  #       expect(Package.count).to eql 0
  #     end

  #     scenario 'I can add a package successfull with custom price and notes' do
  #       product.reload
  #       shipment = Shipment.last
  #       notes = 'Some dummy notes'
  #       price = 400.0

  #       visit shipment_path(shipment)
  #       click_on '+ Añadir paquete'
  #       select product.name, from: 'packages_forms_create_package[product_id]'
  #       fill_in 'packages_forms_create_package[price]', with: price
  #       fill_in 'packages_forms_create_package[notes]', with: notes

  #       expect { click_on 'Guardar' }.to change { shipment.packages.count }.by(1)
  #       package = shipment.packages.last

  #       expect(package.name).to eql product.name
  #       expect(package.price).to eql price
  #       expect(package.status).to eql IN_PREPARATION_STATUS
  #       expect(package.notes).to eql notes
  #       expect(package.product_id).to eql product.id
  #       expect(package.tracking_number).to be_nil
  #       expect(package.carrier).to be_nil

  #       within '#packages-container' do
  #         expect(page).to have_content package.name
  #         expect(page).to have_content price
  #       end
  #     end
  #   end

  #   context 'payments' do
  #     before do
  #       shipment = Shipment.last
  #       create(:package, shipment:)
  #       visit shipment_path(shipment)
  #       find(:link_or_button, '+ Añadir pago').trigger('click')
  #     end

  #     scenario 'I see add payment form' do
  #       within '#modal-section' do
  #         expect(page).to have_content 'Agregar pago'
  #         expect(page).to have_content 'Ingresa el monto y el método de pago'
  #         expect(page).to have_content "Monto total restante a pagar: $#{product.price}USD"
  #         expect(page).to have_content 'Cantidad'
  #         expect(page).to have_content 'Método de pago:'
  #       end
  #     end

  #     scenario 'I see form errors when fields are empty' do
  #       within '#modal-section' do
  #         click_on 'Guardar'
  #         expect(page).to have_content 'La cantidad no debe estar en blanco'
  #         expect(page).to have_content 'El método de pago no debe estar en blanco'
  #       end
  #     end

  #     scenario 'I see form errors if amount is less than 0' do
  #       within '#modal-section' do
  #         fill_in 'payments_forms_create_payment[amount]', with: -1
  #         click_on 'Guardar'
  #         expect(page).to have_content 'La cantidad debe ser mayor a 0'
  #       end
  #     end

  #     scenario 'I see form errors if amount is greater than product price' do
  #       within '#modal-section' do
  #         fill_in 'payments_forms_create_payment[amount]', with: product.price + 100
  #         click_on 'Guardar'
  #         expect(page).to have_content 'La cantidad es mayor al monto pendiente por pagar'
  #       end
  #     end

  #     scenario 'I can add a payment sucessfully' do
  #       within '#modal-section' do
  #         fill_in 'payments_forms_create_payment[amount]', with: product.price
  #         select 'Zelle', from: 'payments_forms_create_payment[payment_method]'
  #         expect { click_on 'Guardar' }.to change { Payment.count }.by(1)
  #         expect(page).to have_content 'PAGO COMPLETADO'
  #       end

  #       within '#payments-container' do
  #         expect(page).to have_content "$100.00 USD"
  #         expect(page).to have_content "ZELLE"
  #       end
  #     end

  #     scenario 'I can delete a payment' do
  #       within '#modal-section' do
  #         fill_in 'payments_forms_create_payment[amount]', with: product.price
  #         select 'Zelle', from: 'payments_forms_create_payment[payment_method]'
  #         click_on 'Guardar'
  #         page.find('#close-modal').click
  #       end

  #       payment = Payment.last
  #       expect(Payment.count).to eql 1

  #       accept_prompt do
  #         find("#delete-payment-#{payment.id}").trigger('click')
  #       end

  #       expect(Payment.count).to eql 0
  #     end
  #   end

  #   context 'shipment number' do
  #     scenario 'I assign shipment number after adding requirements to shipment' do
  #       product.reload
  #       customer.reload
  #       recipient.reload
  #       shipment = Shipment.last
  #       visit shipment_path(shipment)

  #       within '#customers-container' do
  #         click_on 'Buscar'
  #         click_on 'Buscar cliente'
  #         click_on customer.name
  #       end

  #       within '#recipients-container' do
  #         click_on 'Buscar'
  #         find(:link_or_button, 'Buscar destino').trigger('click')
  #         find(:link_or_button, recipient.name).trigger('click')
  #       end

  #       within '#packages-container' do
  #         find(:link_or_button, '+ Añadir paquete').trigger('click')
  #       end

  #       within '#modal-section' do
  #         select product.name, from: 'packages_forms_create_package[product_id]'
  #         click_on 'Guardar'
  #         page.find('#close-modal').click
  #       end

  #       within '#payments-container' do
  #         find(:link_or_button, '+ Añadir pago').trigger('click')
  #       end

  #       within '#modal-section' do
  #         fill_in 'payments_forms_create_payment[amount]', with: product.price
  #         select 'Tarjeta', from: 'payments_forms_create_payment[payment_method]'
  #         click_on 'Guardar'
  #         page.find('#close-modal').click
  #       end

  #       shipment.reload

  #       expect(shipment.customer).to be_present
  #       expect(shipment.recipient).to be_present
  #       expect(shipment.packages).to be_present
  #       expect(shipment.payments).to be_present
  #       expect(shipment.shipment_number).to be_nil
  #       expect(shipment.status).to eql SHIPMENT_DRAFT_STATUS

  #       shipment.packages.each do |package|
  #         expect(package.status).to eql IN_PREPARATION_STATUS
  #       end

  #       find('#ready-to-save-btn').trigger('click')

  #       shipment.reload

  #       expect(shipment.shipment_number).not_to be_nil
  #       expect(shipment.shipment_number).to eql 1
  #       expect(shipment.status).to eql SHIPMENT_SAVED_STATUS

  #       shipment.packages.each do |package|
  #         expect(package.status).to eql READY_TO_SHIP_STATUS
  #       end

  #       expect(page).to have_content 'El número de envio ha sido agregado exitosamente'
  #     end

  #     scenario 'I can edit and save the shipment again without changing the shipment number' do
  #       product.reload
  #       customer.reload
  #       recipient.reload
  #       shipment = Shipment.last
  #       visit shipment_path(shipment)

  #       within '#customers-container' do
  #         click_on 'Buscar'
  #         click_on 'Buscar cliente'
  #         click_on customer.name
  #       end

  #       within '#recipients-container' do
  #         click_on 'Buscar'
  #         find(:link_or_button, 'Buscar destino').trigger('click')
  #         find(:link_or_button, recipient.name).trigger('click')
  #       end

  #       within '#packages-container' do
  #         find(:link_or_button, '+ Añadir paquete').trigger('click')
  #       end

  #       within '#modal-section' do
  #         select product.name, from: 'packages_forms_create_package[product_id]'
  #         click_on 'Guardar'
  #         page.find('#close-modal').click
  #       end

  #       within '#payments-container' do
  #         find(:link_or_button, '+ Añadir pago').trigger('click')
  #       end

  #       within '#modal-section' do
  #         fill_in 'payments_forms_create_payment[amount]', with: product.price
  #         select 'Tarjeta', from: 'payments_forms_create_payment[payment_method]'
  #         click_on 'Guardar'
  #         page.find('#close-modal').click
  #       end

  #       shipment_number = 1

  #       find('#ready-to-save-btn').trigger('click')
  #       shipment.reload
  #       expect(shipment.status).to eql SHIPMENT_SAVED_STATUS
  #       expect(shipment.shipment_number).to eql shipment_number

  #       accept_prompt do
  #         find('#back-to-edit-shipment').trigger('click')
  #       end

  #       shipment.reload
  #       expect(shipment.status).to eql SHIPMENT_EDITABLE_STATUS
  #       expect(shipment.shipment_number).to eql shipment_number

  #       find('#save-shipment').trigger('click')
  #       shipment.reload
  #       expect(shipment.status).to eql SHIPMENT_SAVED_STATUS
  #       expect(shipment.shipment_number).to eql shipment_number
  #     end
  #   end
  # end

  # context 'as system' do
  #   before do
  #     sign_in_as(user_system)
  #     visit shipments_path
  #     click_on 'Añadir envio'
  #   end

  #   scenario 'I have access to shipment_path' do
  #     expect(page).to have_content 'Detalles del envio'
  #     expect(page).to have_content 'Envio No. --'
  #     expect(page).to have_content 'Estatus:'
  #     expect(page).to have_content 'Borrador'
  #     expect(page).to have_content "Viaje: #{trip.date_readable}"

  #     within '#customers-container' do
  #       expect(page).to have_content 'Cliente'
  #       expect(page).to have_content 'Pendiente'
  #       expect(page).to have_content 'Persona que realiza el envio'
  #       expect(page).to have_content 'Sin información del cliente'
  #     end

  #     within '#recipients-container' do
  #       expect(page).to have_content 'Destino'
  #       expect(page).to have_content 'Pendiente'
  #       expect(page).to have_content 'Persona que recibe el envio'
  #       expect(page).to have_content 'Sin información del destino'
  #     end

  #     within '#packages-container' do
  #       expect(page).to have_content 'Paquetes'
  #       expect(page).to have_content 'Nombre'
  #       expect(page).to have_content 'Precio'
  #     end

  #     within '#payments-container' do
  #       expect(page).to have_content 'Pagos'
  #     end

  #     expect(page).to have_content 'Cancelar envio'
  #     expect(page).to have_content 'Imprimir recibo'
  #   end

  #   scenario 'I can cancel a shipment' do
  #     expect {
  #       accept_prompt do
  #         find('#cancel-shipment-btn').trigger('click')
  #       end
  #     }.to change { Shipment.count }.by(-1)

  #     expect(page).to have_content 'El envio ha sido cancelado'
  #   end

  #   context 'breadcumb' do
  #     scenario 'I can go back to shipments index page' do
  #       click_on 'Regresar'

  #       expect(page).to have_current_path(shipments_path)
  #     end
  #   end

  #   context 'customer' do
  #     scenario 'I see form errors if fields are empty' do
  #       click_on 'Crear cliente'
  #       click_on 'Guardar'

  #       expect(page).to have_content 'El nombre no debe estar en blanco'
  #       expect(page).to have_content 'La lada no debe estar en blanco'
  #       expect(page).to have_content 'El telefono no debe estar en blanco'
  #     end

  #     scenario 'I see form errors if phone is invalid' do
  #       click_on 'Crear cliente'
  #       fill_in 'shipments_forms_add_customer[phone]', with: '123456789a'

  #       click_on 'Guardar'

  #       expect(page).to have_content 'El telefono debe tener solo números'
  #     end

  #     scenario 'I see form errors if phone length is less than 10 characters' do
  #       click_on 'Crear cliente'
  #       fill_in 'shipments_forms_add_customer[phone]', with: '1234567'

  #       click_on 'Guardar'

  #       expect(page).to have_content 'El telefono debe ser de 10 caracteres'
  #     end

  #     scenario 'I see form errors if phone has been registered' do
  #       customer.reload
  #       shipment = Shipment.last

  #       visit shipment_path(shipment)
  #       click_on 'Crear cliente'
  #       fill_in 'shipments_forms_add_customer[phone]', with: customer.phone

  #       click_on 'Guardar'

  #       expect(page).to have_content 'El telefono ya esta registrado'
  #     end

  #     scenario 'I can create a customer successfully' do
  #       name = 'John Smith'
  #       phone = '1234567890'
  #       phone_code = '+1'

  #       click_on 'Crear cliente'
  #       fill_in 'shipments_forms_add_customer[name]', with: name
  #       fill_in 'shipments_forms_add_customer[phone]', with: phone
  #       select phone_code, from: 'shipments_forms_add_customer[phone_code]'

  #       expect { click_on 'Guardar' }.to change { Customer.count }.by(1)
  #       shipment = Shipment.last

  #       expect(shipment.customer).to be_present
  #       expect(shipment.customer_name).to eql name
  #       expect(shipment.customer_phone).to eql phone
  #       expect(shipment.customer_phone_code).to eql '1'
  #       expect(page).to have_content 'Cliente agregado'
  #     end

  #     describe 'by searching' do
  #       scenario 'I can add a customer by searching by name' do
  #         customer.reload
  #         shipment = Shipment.last

  #         visit shipment_path(shipment)

  #         within '#customers-container' do
  #           click_on 'Buscar'
  #           fill_in 'shipments_forms_search_customer[name]', with: customer.name
  #           click_on 'Buscar cliente'
  #           expect { click_on customer.name }.not_to change { Customer.count }
  #         end

  #         shipment = Shipment.last
  #         expect(shipment.customer).to be_present
  #         expect(shipment.customer_name).to eql customer.name
  #         expect(shipment.customer_phone).to eql customer.phone
  #         expect(shipment.customer_phone_code).to eql customer.phone_code
  #         expect(page).to have_content "NOMBRE: #{shipment.customer_name}"
  #         expect(page).to have_content "TELÉFONO: #{shipment.customer_full_number}"
  #         expect(page).to have_content 'Cliente agregado'
  #       end

  #       scenario 'I can add a customer by searching by phone' do
  #         customer.reload
  #         shipment = Shipment.last

  #         visit shipment_path(shipment)

  #         within '#customers-container' do
  #           click_on 'Buscar'
  #           fill_in 'shipments_forms_search_customer[phone]', with: customer.phone
  #           click_on 'Buscar cliente'
  #           expect { click_on customer.name }.not_to change { Customer.count }
  #         end

  #         shipment = Shipment.last
  #         expect(shipment.customer).to be_present
  #         expect(shipment.customer_name).to eql customer.name
  #         expect(shipment.customer_phone).to eql customer.phone
  #         expect(shipment.customer_phone_code).to eql customer.phone_code
  #         expect(page).to have_content "NOMBRE: #{shipment.customer_name}"
  #         expect(page).to have_content "TELÉFONO: #{shipment.customer_full_number}"
  #         expect(page).to have_content 'Cliente agregado'
  #       end
  #     end
  #   end

  #   context 'recipient' do
  #     scenario 'I see form errors if fields are empty' do
  #       within '#recipients-container' do
  #         click_on 'Crear destino'
  #         find('input[value="Guardar"]').trigger('click')

  #         expect(page).to have_content 'El nombre no debe estar en blanco'
  #         expect(page).to have_content 'La ciudad no debe estar en blanco'
  #         expect(page).to have_content 'El estado no debe estar en blanco'
  #         expect(page).to have_content 'El lugar de entrega no debe estar en blanco'
  #       end
  #     end

  #     scenario 'I see form errors if phone is invalid' do
  #       within '#recipients-container' do
  #         click_on 'Crear destino'
  #         fill_in 'shipments_forms_add_recipient[phone]', with: '123456789a'
  #         find('input[value="Guardar"]').trigger('click')

  #         expect(page).to have_content 'El teléfono debe tener solo números'
  #       end
  #     end

  #     scenario 'I see form errors if phone length is less than 10 characters' do
  #       within '#recipients-container' do
  #         click_on 'Crear destino'
  #         fill_in 'shipments_forms_add_recipient[phone]', with: '123'
  #         find('input[value="Guardar"]').trigger('click')

  #         expect(page).to have_content 'El teléfono debe ser de 10 caracteres'
  #       end
  #     end

  #     scenario 'I see form errors if zip_code and address are blank when delivery type is home' do
  #       within '#recipients-container' do
  #         click_on 'Crear destino'
  #         find('#shipments_forms_add_recipient_delivery_type_home').trigger('click')
  #         find('input[value="Guardar"]').trigger('click')

  #         expect(page).to have_content 'La direccion no debe estar en blanco'
  #         expect(page).to have_content 'El codigo postal no debe estar en blanco'
  #       end
  #     end

  #     scenario 'I see form errors if address are blank when delivery type is puck_up' do
  #       within '#recipients-container' do
  #         click_on 'Crear destino'
  #         find('#shipments_forms_add_recipient_delivery_type_pick_up').trigger('click')
  #         find('input[value="Guardar"]').trigger('click')

  #         expect(page).to have_content 'La direccion no debe estar en blanco'
  #       end
  #     end

  #     scenario 'I can create a recipient successfully when delivery type is home' do
  #       within '#recipients-container' do
  #         name = 'Ana Smith'
  #         phone = '0987654321'
  #         city = 'Puebla'
  #         state = 'Puebla'
  #         zip_code = '12345'
  #         home_address = 'My new address'

  #         click_on 'Crear destino'
  #         fill_in 'shipments_forms_add_recipient[name]', with: name
  #         fill_in 'shipments_forms_add_recipient[phone]', with: phone
  #         fill_in 'shipments_forms_add_recipient[city]', with: city
  #         select state, from: 'shipments_forms_add_recipient[state]'
  #         find('#shipments_forms_add_recipient_delivery_type_home').trigger('click')
  #         fill_in 'shipments_forms_add_recipient[zip_code]', with: zip_code
  #         fill_in 'shipments_forms_add_recipient[home_address]', with: home_address

  #         expect {
  #           find('input[value="Guardar"]').trigger('click')
  #         }.to change { Recipient.count }.by(1)

  #         shipment = Shipment.last
  #         expect(shipment.recipient).to be_present
  #         expect(shipment.recipient_name).to eql name
  #         expect(shipment.recipient_phone).to eql phone
  #         expect(shipment.recipient_city).to eql city
  #         expect(shipment.recipient_state).to eql state.upcase
  #         expect(shipment.recipient_zip_code).to eql zip_code
  #         expect(shipment.recipient_home_address).to eql home_address
  #         expect(shipment.recipient_pickup_location).to eql nil
  #         expect(shipment.recipient_delivery_type).to eql 'home'

  #         expect(page).to have_content 'Destino agregado'
  #         expect(page).to have_content "NOMBRE: #{name}"
  #         expect(page).to have_content "TELÉFONO: #{phone}"
  #         expect(page).to have_content "CIUDAD: #{city}"
  #         expect(page).to have_content "ESTADO: #{state.upcase}"
  #         expect(page).to have_content "CÓDIGO POSTAL: #{zip_code}"
  #         expect(page).to have_content 'DIRECCIÓN DE CASA:'
  #         expect(page).to have_content home_address
  #       end
  #     end

  #     scenario 'I can create a recipient successfully when delivery type is pick_up' do
  #       within '#recipients-container' do
  #         name = 'Ana Smith'
  #         phone = '0987654321'
  #         city = 'Puebla'
  #         state = 'Puebla'
  #         pickup_location = 'My pick up address'

  #         click_on 'Crear destino'
  #         fill_in 'shipments_forms_add_recipient[name]', with: name
  #         fill_in 'shipments_forms_add_recipient[phone]', with: phone
  #         fill_in 'shipments_forms_add_recipient[city]', with: city
  #         select state, from: 'shipments_forms_add_recipient[state]'
  #         find('#shipments_forms_add_recipient_delivery_type_pick_up').trigger('click')
  #         fill_in 'shipments_forms_add_recipient[pickup_location]', with: pickup_location

  #         expect {
  #           find('input[value="Guardar"]').trigger('click')
  #         }.to change { Recipient.count }.by(1)

  #         shipment = Shipment.last
  #         expect(shipment.recipient).to be_present
  #         expect(shipment.recipient_name).to eql name
  #         expect(shipment.recipient_phone).to eql phone
  #         expect(shipment.recipient_city).to eql city
  #         expect(shipment.recipient_state).to eql state.upcase
  #         expect(shipment.recipient_zip_code).to eql nil
  #         expect(shipment.recipient_home_address).to eql nil
  #         expect(shipment.recipient_delivery_type).to eql 'pick_up'
  #         expect(shipment.recipient_pickup_location).to eql pickup_location

  #         expect(page).to have_content 'Destino agregado'
  #         expect(page).to have_content "NOMBRE: #{name}"
  #         expect(page).to have_content "TELÉFONO: #{phone}"
  #         expect(page).to have_content "CIUDAD: #{city}"
  #         expect(page).to have_content "ESTADO: #{state.upcase}"
  #         expect(page).to have_content 'DIRECCIÓN DE OFICINAS:'
  #         expect(page).to have_content pickup_location
  #       end
  #     end

  #     describe 'by searching' do
  #       scenario 'I can add a recipient by searching by name' do
  #         recipient.reload
  #         shipment = Shipment.last

  #         visit shipment_path(shipment)

  #         within '#recipients-container' do
  #           click_on 'Buscar'
  #           fill_in 'shipments_forms_search_recipient[name]', with: recipient.name
  #           find(:link_or_button, 'Buscar destino').trigger('click')
  #           expect {
  #             find(:link_or_button, recipient.name).trigger('click')
  #           }.not_to change { Recipient.count }
  #         end

  #         shipment = Shipment.last
  #         expect(shipment.recipient).to be_present
  #         expect(shipment.recipient_name).to eql recipient.name
  #         expect(shipment.recipient_phone).to eql recipient.phone
  #         expect(shipment.recipient_city).to eql recipient.city
  #         expect(shipment.recipient_state).to eql recipient.state.upcase
  #         expect(shipment.recipient_zip_code).to eql recipient.zip_code
  #         expect(shipment.recipient_home_address).to eql recipient.home_address
  #         expect(shipment.recipient_pickup_location).to eql nil
  #         expect(shipment.recipient_delivery_type).to eql 'home'

  #         expect(page).to have_content 'Destino agregado'
  #         expect(page).to have_content "NOMBRE: #{recipient.name}"
  #         expect(page).to have_content "TELÉFONO: #{recipient.phone}"
  #         expect(page).to have_content "CIUDAD: #{recipient.city}"
  #         expect(page).to have_content "ESTADO: #{recipient.state.upcase}"
  #         expect(page).to have_content "CÓDIGO POSTAL: #{recipient.zip_code}"
  #         expect(page).to have_content 'DIRECCIÓN DE CASA:'
  #         expect(page).to have_content recipient.home_address
  #       end

  #       scenario 'I can add a recipient by searching by phone' do
  #         recipient.reload
  #         shipment = Shipment.last

  #         visit shipment_path(shipment)

  #         within '#recipients-container' do
  #           click_on 'Buscar'
  #           fill_in 'shipments_forms_search_recipient[phone]', with: recipient.phone
  #           find(:link_or_button, 'Buscar destino').trigger('click')
  #           expect {
  #             find(:link_or_button, recipient.name).trigger('click')
  #           }.not_to change { Recipient.count }
  #         end

  #         shipment = Shipment.last
  #         expect(shipment.recipient).to be_present
  #         expect(shipment.recipient_name).to eql recipient.name
  #         expect(shipment.recipient_phone).to eql recipient.phone
  #         expect(shipment.recipient_city).to eql recipient.city
  #         expect(shipment.recipient_state).to eql recipient.state.upcase
  #         expect(shipment.recipient_zip_code).to eql recipient.zip_code
  #         expect(shipment.recipient_home_address).to eql recipient.home_address
  #         expect(shipment.recipient_pickup_location).to eql nil
  #         expect(shipment.recipient_delivery_type).to eql 'home'

  #         expect(page).to have_content 'Destino agregado'
  #         expect(page).to have_content "NOMBRE: #{recipient.name}"
  #         expect(page).to have_content "TELÉFONO: #{recipient.phone}"
  #         expect(page).to have_content "CIUDAD: #{recipient.city}"
  #         expect(page).to have_content "ESTADO: #{recipient.state.upcase}"
  #         expect(page).to have_content "CÓDIGO POSTAL: #{recipient.zip_code}"
  #         expect(page).to have_content 'DIRECCIÓN DE CASA:'
  #         expect(page).to have_content recipient.home_address
  #       end

  #       scenario 'I can add a recipient by searching by zip_code' do
  #         recipient.reload
  #         shipment = Shipment.last

  #         visit shipment_path(shipment)

  #         within '#recipients-container' do
  #           click_on 'Buscar'
  #           fill_in 'shipments_forms_search_recipient[zip_code]', with: recipient.zip_code
  #           find(:link_or_button, 'Buscar destino').trigger('click')
  #           expect {
  #             find(:link_or_button, recipient.name).trigger('click')
  #           }.not_to change { Recipient.count }
  #         end

  #         shipment = Shipment.last
  #         expect(shipment.recipient).to be_present
  #         expect(shipment.recipient_name).to eql recipient.name
  #         expect(shipment.recipient_phone).to eql recipient.phone
  #         expect(shipment.recipient_city).to eql recipient.city
  #         expect(shipment.recipient_state).to eql recipient.state.upcase
  #         expect(shipment.recipient_zip_code).to eql recipient.zip_code
  #         expect(shipment.recipient_home_address).to eql recipient.home_address
  #         expect(shipment.recipient_pickup_location).to eql nil
  #         expect(shipment.recipient_delivery_type).to eql 'home'

  #         expect(page).to have_content 'Destino agregado'
  #         expect(page).to have_content "NOMBRE: #{recipient.name}"
  #         expect(page).to have_content "TELÉFONO: #{recipient.phone}"
  #         expect(page).to have_content "CIUDAD: #{recipient.city}"
  #         expect(page).to have_content "ESTADO: #{recipient.state.upcase}"
  #         expect(page).to have_content "CÓDIGO POSTAL: #{recipient.zip_code}"
  #         expect(page).to have_content 'DIRECCIÓN DE CASA:'
  #         expect(page).to have_content recipient.home_address
  #       end
  #     end
  #   end

  #   context 'packages' do
  #     before do
  #       click_on '+ Añadir paquete'
  #     end

  #     scenario 'I see add packages form' do
  #       expect(page).to have_content 'Agregar paquete'
  #       expect(page).to have_content 'Ingresa el paquete a agregar al envio'
  #       expect(page).to have_content 'Producto'
  #       expect(page).to have_content 'Precio personalizado (opcional)'
  #       expect(page).to have_content 'El precio colocado sustituirá el precio guardado del producto'
  #       expect(page).to have_content 'Notas'
  #     end

  #     scenario 'I can close add package modal' do
  #       expect(page).to have_content 'Ingresa el paquete a agregar al envio'
  #       page.find('#close-modal').click
  #       expect(page).not_to have_content 'Ingresa el paquete a agregar al envio'
  #     end

  #     scenario 'I see form errors when fields are empty' do
  #       click_on 'Guardar'
  #       expect(page).to have_content 'El producto no debe estar en blanco'
  #     end

  #     scenario 'I see form errors if price is less than 0' do
  #       fill_in 'packages_forms_create_package[price]', with: -1
  #       click_on 'Guardar'

  #       expect(page).to have_content 'El precio debe ser mayor a 0'
  #     end

  #     scenario 'I can add a package successfully' do
  #       product.reload
  #       shipment = Shipment.last

  #       visit shipment_path(shipment)
  #       click_on '+ Añadir paquete'
  #       select product.name, from: 'packages_forms_create_package[product_id]'

  #       expect { click_on 'Guardar' }.to change { shipment.packages.count }.by(1)
  #       package = shipment.packages.last

  #       expect(package.name).to eql product.name
  #       expect(package.price).to eql product.price
  #       expect(package.status).to eql IN_PREPARATION_STATUS
  #       expect(package.notes).to be_nil
  #       expect(package.product_id).to eql product.id
  #       expect(package.tracking_number).to be_nil
  #       expect(package.carrier).to be_nil

  #       within '#packages-container' do
  #         expect(page).to have_content package.name
  #         expect(page).to have_content package.price
  #       end
  #     end

  #     scenario 'I can edit a package successfully' do
  #       product.reload
  #       product2 = create(:product, name: 'Cellphone')
  #       shipment = Shipment.last

  #       visit shipment_path(shipment)
  #       click_on '+ Añadir paquete'
  #       select product.name, from: 'packages_forms_create_package[product_id]'
  #       click_on 'Guardar'
  #       page.find('#close-modal').click

  #       package = shipment.packages.last

  #       expect(package.name).to eql product.name
  #       expect(package.price).to eql product.price

  #       within '#packages-container' do
  #         find("#edit-package-#{package.id}").trigger('click')
  #       end

  #       within '#modal-section' do
  #         expect(page).to have_content 'Editar paquete'
  #         expect(page).to have_content 'Ingresa la información a actualizar'
  #         select product2.name, from: 'packages_forms_update_package[product_id]'
  #         fill_in 'packages_forms_update_package[price]', with: 550.0
  #         click_on 'Guardar'
  #       end

  #       package = shipment.packages.last

  #       expect(package.name).not_to eql product.name
  #       expect(package.price).not_to eql product.price
  #       expect(package.name).to eql product2.name
  #       expect(package.price).to eql 550.0
  #     end

  #     scenario 'I can delete a package successfully' do
  #       product.reload
  #       shipment = Shipment.last

  #       visit shipment_path(shipment)
  #       click_on '+ Añadir paquete'
  #       select product.name, from: 'packages_forms_create_package[product_id]'
  #       click_on 'Guardar'
  #       page.find('#close-modal').click
  #       package = Package.last
  #       expect(Package.count).to eql 1

  #       within '#packages-container' do
  #         accept_prompt do
  #           find("#delete-package-#{package.id}").trigger('click')
  #         end
  #       end

  #       expect(Package.count).to eql 0
  #     end

  #     scenario 'I can add a package successfull with custom price and notes' do
  #       product.reload
  #       shipment = Shipment.last
  #       notes = 'Some dummy notes'
  #       price = 400.0

  #       visit shipment_path(shipment)
  #       click_on '+ Añadir paquete'
  #       select product.name, from: 'packages_forms_create_package[product_id]'
  #       fill_in 'packages_forms_create_package[price]', with: price
  #       fill_in 'packages_forms_create_package[notes]', with: notes

  #       expect { click_on 'Guardar' }.to change { shipment.packages.count }.by(1)
  #       package = shipment.packages.last

  #       expect(package.name).to eql product.name
  #       expect(package.price).to eql price
  #       expect(package.status).to eql IN_PREPARATION_STATUS
  #       expect(package.notes).to eql notes
  #       expect(package.product_id).to eql product.id
  #       expect(package.tracking_number).to be_nil
  #       expect(package.carrier).to be_nil

  #       within '#packages-container' do
  #         expect(page).to have_content package.name
  #         expect(page).to have_content price
  #       end
  #     end
  #   end

  #   context 'payments' do
  #     before do
  #       shipment = Shipment.last
  #       create(:package, shipment:)
  #       visit shipment_path(shipment)
  #       find(:link_or_button, '+ Añadir pago').trigger('click')
  #     end

  #     scenario 'I see add payment form' do
  #       within '#modal-section' do
  #         expect(page).to have_content 'Agregar pago'
  #         expect(page).to have_content 'Ingresa el monto y el método de pago'
  #         expect(page).to have_content "Monto total restante a pagar: $#{product.price}USD"
  #         expect(page).to have_content 'Cantidad'
  #         expect(page).to have_content 'Método de pago:'
  #       end
  #     end

  #     scenario 'I see form errors when fields are empty' do
  #       within '#modal-section' do
  #         click_on 'Guardar'
  #         expect(page).to have_content 'La cantidad no debe estar en blanco'
  #         expect(page).to have_content 'El método de pago no debe estar en blanco'
  #       end
  #     end

  #     scenario 'I see form errors if amount is less than 0' do
  #       within '#modal-section' do
  #         fill_in 'payments_forms_create_payment[amount]', with: -1
  #         click_on 'Guardar'
  #         expect(page).to have_content 'La cantidad debe ser mayor a 0'
  #       end
  #     end

  #     scenario 'I see form errors if amount is greater than product price' do
  #       within '#modal-section' do
  #         fill_in 'payments_forms_create_payment[amount]', with: product.price + 100
  #         click_on 'Guardar'
  #         expect(page).to have_content 'La cantidad es mayor al monto pendiente por pagar'
  #       end
  #     end

  #     scenario 'I can add a payment sucessfully' do
  #       within '#modal-section' do
  #         fill_in 'payments_forms_create_payment[amount]', with: product.price
  #         select 'Zelle', from: 'payments_forms_create_payment[payment_method]'
  #         expect { click_on 'Guardar' }.to change { Payment.count }.by(1)
  #         expect(page).to have_content 'PAGO COMPLETADO'
  #       end

  #       within '#payments-container' do
  #         expect(page).to have_content "$100.00 USD"
  #         expect(page).to have_content "ZELLE"
  #       end
  #     end

  #     scenario 'I can delete a payment' do
  #       within '#modal-section' do
  #         fill_in 'payments_forms_create_payment[amount]', with: product.price
  #         select 'Zelle', from: 'payments_forms_create_payment[payment_method]'
  #         click_on 'Guardar'
  #         page.find('#close-modal').click
  #       end

  #       payment = Payment.last
  #       expect(Payment.count).to eql 1

  #       accept_prompt do
  #         find("#delete-payment-#{payment.id}").trigger('click')
  #       end

  #       expect(Payment.count).to eql 0
  #     end
  #   end

  #   context 'shipment number' do
  #     scenario 'I assign shipment number after adding requirements to shipment' do
  #       product.reload
  #       customer.reload
  #       recipient.reload
  #       shipment = Shipment.last
  #       visit shipment_path(shipment)

  #       within '#customers-container' do
  #         click_on 'Buscar'
  #         click_on 'Buscar cliente'
  #         click_on customer.name
  #       end

  #       within '#recipients-container' do
  #         click_on 'Buscar'
  #         find(:link_or_button, 'Buscar destino').trigger('click')
  #         find(:link_or_button, recipient.name).trigger('click')
  #       end

  #       within '#packages-container' do
  #         find(:link_or_button, '+ Añadir paquete').trigger('click')
  #       end

  #       within '#modal-section' do
  #         select product.name, from: 'packages_forms_create_package[product_id]'
  #         click_on 'Guardar'
  #         page.find('#close-modal').click
  #       end

  #       within '#payments-container' do
  #         find(:link_or_button, '+ Añadir pago').trigger('click')
  #       end

  #       within '#modal-section' do
  #         fill_in 'payments_forms_create_payment[amount]', with: product.price
  #         select 'Tarjeta', from: 'payments_forms_create_payment[payment_method]'
  #         click_on 'Guardar'
  #         page.find('#close-modal').click
  #       end

  #       shipment.reload

  #       expect(shipment.customer).to be_present
  #       expect(shipment.recipient).to be_present
  #       expect(shipment.packages).to be_present
  #       expect(shipment.payments).to be_present
  #       expect(shipment.shipment_number).to be_nil
  #       expect(shipment.status).to eql SHIPMENT_DRAFT_STATUS

  #       shipment.packages.each do |package|
  #         expect(package.status).to eql IN_PREPARATION_STATUS
  #       end

  #       find('#ready-to-save-btn').trigger('click')

  #       shipment.reload

  #       expect(shipment.shipment_number).not_to be_nil
  #       expect(shipment.shipment_number).to eql 1
  #       expect(shipment.status).to eql SHIPMENT_SAVED_STATUS

  #       shipment.packages.each do |package|
  #         expect(package.status).to eql READY_TO_SHIP_STATUS
  #       end

  #       expect(page).to have_content 'El número de envio ha sido agregado exitosamente'
  #     end

  #     scenario 'I can edit and save the shipment again without changing the shipment number' do
  #       product.reload
  #       customer.reload
  #       recipient.reload
  #       shipment = Shipment.last
  #       visit shipment_path(shipment)

  #       within '#customers-container' do
  #         click_on 'Buscar'
  #         click_on 'Buscar cliente'
  #         click_on customer.name
  #       end

  #       within '#recipients-container' do
  #         click_on 'Buscar'
  #         find(:link_or_button, 'Buscar destino').trigger('click')
  #         find(:link_or_button, recipient.name).trigger('click')
  #       end

  #       within '#packages-container' do
  #         find(:link_or_button, '+ Añadir paquete').trigger('click')
  #       end

  #       within '#modal-section' do
  #         select product.name, from: 'packages_forms_create_package[product_id]'
  #         click_on 'Guardar'
  #         page.find('#close-modal').click
  #       end

  #       within '#payments-container' do
  #         find(:link_or_button, '+ Añadir pago').trigger('click')
  #       end

  #       within '#modal-section' do
  #         fill_in 'payments_forms_create_payment[amount]', with: product.price
  #         select 'Tarjeta', from: 'payments_forms_create_payment[payment_method]'
  #         click_on 'Guardar'
  #         page.find('#close-modal').click
  #       end

  #       shipment_number = 1

  #       find('#ready-to-save-btn').trigger('click')
  #       shipment.reload
  #       expect(shipment.status).to eql SHIPMENT_SAVED_STATUS
  #       expect(shipment.shipment_number).to eql shipment_number

  #       accept_prompt do
  #         find('#back-to-edit-shipment').trigger('click')
  #       end

  #       shipment.reload
  #       expect(shipment.status).to eql SHIPMENT_EDITABLE_STATUS
  #       expect(shipment.shipment_number).to eql shipment_number

  #       find('#save-shipment').trigger('click')
  #       shipment.reload
  #       expect(shipment.status).to eql SHIPMENT_SAVED_STATUS
  #       expect(shipment.shipment_number).to eql shipment_number
  #     end
  #   end
  # end
end
