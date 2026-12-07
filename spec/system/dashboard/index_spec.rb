# frozen_string_literal: true

require 'system_helper'

RSpec.describe 'Dashboard', type: :system do
  let(:user) { create(:user) }
  let(:user_employee) { create(:user, :as_employee) }
  let(:user_system) { create(:user, :as_system) }

  scenario 'I can not visit dashboard page if not login' do
    visit root_path
    expect(page).to have_content 'Inicia sesión para administrar tus envíos.'
  end

  context 'as employee' do
    before do
      sign_in_as(user_employee)
      visit root_path
    end

    describe 'without data' do
      scenario 'I can visit dashboard page if login' do
        expect(page).to have_content 'Hola, Test User'
        expect(page).to have_content 'Este es un resumen general de la operación.'
        expect(page).to have_content 'Información registrada en los últimos 30 dias'
        expect(page).to have_content 'Viajes activos'
        expect(page).to have_content 'Envios registrados'
        expect(page).to have_content 'Clientes registrados'
        expect(page).to have_content 'Nuevos productos'
        expect(page).to have_content 'Accesos rápidos'
        expect(page).to have_content 'Selecciona una tarjeta para ir directo a esa sección'
        expect(page).to have_content 'Ver viajes programados en curso'
        expect(page).to have_content 'Registrar un nuevo envio'
        expect(page).to have_content 'Dar de alta un nuevo cliente'
        expect(page).to have_content 'Agregar un nuevo producto'
      end
    end

    describe 'with data' do
      let(:shipments_counter) { 1 }
      let(:customers_counter) { 2 }
      let(:trips_counter) { 3 }
      let(:products_counter) { 4 }

      before do
        products_counter.times { create(:product) }
        trips_counter.times { create(:trip) }
        customers_counter.times { create(:customer) }
        shipments_counter.times { create(:shipment, shipment_number: 1, status: SHIPMENT_SAVED_STATUS, registered_at: Time.zone.now) }
        visit root_path
      end

      scenario 'I can visit dashboard page if login' do
        expect(page).to have_content 'Hola, Test User'
        expect(page).to have_content 'Este es un resumen general de la operación.'
        expect(page).to have_content 'Información registrada en los últimos 30 dias'
        expect(page).to have_content trips_counter
        expect(page).to have_content 'Viajes activos'
        expect(page).to have_content  shipments_counter
        expect(page).to have_content 'Envios registrados'
        expect(page).to have_content customers_counter + shipments_counter
        expect(page).to have_content 'Clientes registrados'
        expect(page).to have_content products_counter
        expect(page).to have_content 'Nuevos productos'
        expect(page).to have_content 'Accesos rápidos'
        expect(page).to have_content 'Selecciona una tarjeta para ir directo a esa sección'
        expect(page).to have_content 'Ver viajes programados en curso'
        expect(page).to have_content 'Registrar un nuevo envio'
        expect(page).to have_content 'Dar de alta un nuevo cliente'
        expect(page).to have_content 'Agregar un nuevo producto'
      end
    end

    scenario 'I can visit shipments page' do
      click_on 'Envios'

      expect(page).to have_current_path(shipments_path)

      within '#page-nav' do
        expect(page).to have_content 'Envios'
      end
    end

    scenario 'I can visit trips page' do
      click_on 'Viajes'

      expect(page).to have_current_path(trips_path)

      within '#page-nav' do
        expect(page).to have_content 'Viajes'
      end
    end

    scenario 'I can visit shipping labels page' do
      click_on 'Guias de rastreo'

      expect(page).to have_current_path(shipping_labels_path)

      within '#page-nav' do
        expect(page).to have_content 'Guias de rastreo'
      end
    end

    scenario 'I can visit package statuses page' do
      click_on 'Estatus de paquetes'

      expect(page).to have_current_path(packages_statuses_path)

      within '#page-nav' do
        expect(page).to have_content 'Estatus de paquetes'
      end
    end

    scenario 'I can visit customers page' do
      click_on 'Clientes'

      expect(page).to have_current_path(customers_path)

      within '#page-nav' do
        expect(page).to have_content 'Clientes'
      end
    end

    scenario 'I can visit recipients page' do
      click_on 'Destinos'

      expect(page).to have_current_path(recipients_path)

      within '#page-nav' do
        expect(page).to have_content 'Destinos'
      end
    end

    scenario 'I can visit products page' do
      click_on 'Productos'

      expect(page).to have_current_path(products_path)

      within '#page-nav' do
        expect(page).to have_content 'Productos'
      end
    end

    scenario 'I can visit expenses page' do
      click_on 'Gastos'

      expect(page).to have_current_path(expenses_path)

      within '#page-nav' do
        expect(page).to have_content 'Gastos'
      end
    end

    scenario 'I can visit expenses page' do
      click_on 'Reportes'

      expect(page).to have_current_path(reports_path)

      within '#page-nav' do
        expect(page).to have_content 'Reportes'
      end
    end

    scenario 'I do not see users link' do
      expect(page).not_to have_content 'Administración'
      expect(page).not_to have_content 'Usuarios'
    end
  end

  context 'as owner' do
    before do
      sign_in_as(user)
      visit root_path
    end

    describe 'without data' do
      scenario 'I can visit dashboard page if login' do
        expect(page).to have_content 'Hola, Test User'
        expect(page).to have_content 'Este es un resumen general de la operación.'
        expect(page).to have_content 'Información registrada en los últimos 30 dias'
        expect(page).to have_content 'Viajes activos'
        expect(page).to have_content 'Envios registrados'
        expect(page).to have_content 'Clientes registrados'
        expect(page).to have_content 'Nuevos productos'
        expect(page).to have_content 'Accesos rápidos'
        expect(page).to have_content 'Selecciona una tarjeta para ir directo a esa sección'
        expect(page).to have_content 'Ver viajes programados en curso'
        expect(page).to have_content 'Registrar un nuevo envio'
        expect(page).to have_content 'Dar de alta un nuevo cliente'
        expect(page).to have_content 'Agregar un nuevo producto'
      end
    end

    describe 'with data' do
      let(:shipments_counter) { 1 }
      let(:customers_counter) { 2 }
      let(:trips_counter) { 3 }
      let(:products_counter) { 4 }

      before do
        products_counter.times { create(:product) }
        trips_counter.times { create(:trip) }
        customers_counter.times { create(:customer) }
        shipments_counter.times { create(:shipment, shipment_number: 1, status: SHIPMENT_SAVED_STATUS, registered_at: Time.zone.now) }
        visit root_path
      end

      scenario 'I can visit dashboard page if login' do
        expect(page).to have_content 'Hola, Test User'
        expect(page).to have_content 'Este es un resumen general de la operación.'
        expect(page).to have_content 'Información registrada en los últimos 30 dias'
        expect(page).to have_content trips_counter
        expect(page).to have_content 'Viajes activos'
        expect(page).to have_content  shipments_counter
        expect(page).to have_content 'Envios registrados'
        expect(page).to have_content customers_counter + shipments_counter
        expect(page).to have_content 'Clientes registrados'
        expect(page).to have_content products_counter
        expect(page).to have_content 'Nuevos productos'
        expect(page).to have_content 'Accesos rápidos'
        expect(page).to have_content 'Selecciona una tarjeta para ir directo a esa sección'
        expect(page).to have_content 'Ver viajes programados en curso'
        expect(page).to have_content 'Registrar un nuevo envio'
        expect(page).to have_content 'Dar de alta un nuevo cliente'
        expect(page).to have_content 'Agregar un nuevo producto'
      end
    end

    scenario 'I can visit shipments page' do
      click_on 'Envios'

      expect(page).to have_current_path(shipments_path)

      within '#page-nav' do
        expect(page).to have_content 'Envios'
      end
    end

    scenario 'I can visit trips page' do
      click_on 'Viajes'

      expect(page).to have_current_path(trips_path)

      within '#page-nav' do
        expect(page).to have_content 'Viajes'
      end
    end

    scenario 'I can visit shipping labels page' do
      click_on 'Guias de rastreo'

      expect(page).to have_current_path(shipping_labels_path)

      within '#page-nav' do
        expect(page).to have_content 'Guias de rastreo'
      end
    end

    scenario 'I can visit package statuses page' do
      click_on 'Estatus de paquetes'

      expect(page).to have_current_path(packages_statuses_path)

      within '#page-nav' do
        expect(page).to have_content 'Estatus de paquetes'
      end
    end

    scenario 'I can visit customers page' do
      click_on 'Clientes'

      expect(page).to have_current_path(customers_path)

      within '#page-nav' do
        expect(page).to have_content 'Clientes'
      end
    end

    scenario 'I can visit recipients page' do
      click_on 'Destinos'

      expect(page).to have_current_path(recipients_path)

      within '#page-nav' do
        expect(page).to have_content 'Destinos'
      end
    end

    scenario 'I can visit products page' do
      click_on 'Productos'

      expect(page).to have_current_path(products_path)

      within '#page-nav' do
        expect(page).to have_content 'Productos'
      end
    end

    scenario 'I can visit expenses page' do
      click_on 'Gastos'

      expect(page).to have_current_path(expenses_path)

      within '#page-nav' do
        expect(page).to have_content 'Gastos'
      end
    end

    scenario 'I can visit expenses page' do
      click_on 'Reportes'

      expect(page).to have_current_path(reports_path)

      within '#page-nav' do
        expect(page).to have_content 'Reportes'
      end
    end
  end

  context 'as system' do
    before do
      sign_in_as(user_system)
      visit root_path
    end

    describe 'without data' do
      scenario 'I can visit dashboard page if login' do
        expect(page).to have_content 'Hola, Test User'
        expect(page).to have_content 'Este es un resumen general de la operación.'
        expect(page).to have_content 'Información registrada en los últimos 30 dias'
        expect(page).to have_content 'Viajes activos'
        expect(page).to have_content 'Envios registrados'
        expect(page).to have_content 'Clientes registrados'
        expect(page).to have_content 'Nuevos productos'
        expect(page).to have_content 'Accesos rápidos'
        expect(page).to have_content 'Selecciona una tarjeta para ir directo a esa sección'
        expect(page).to have_content 'Ver viajes programados en curso'
        expect(page).to have_content 'Registrar un nuevo envio'
        expect(page).to have_content 'Dar de alta un nuevo cliente'
        expect(page).to have_content 'Agregar un nuevo producto'
      end
    end

    describe 'with data' do
      let(:shipments_counter) { 1 }
      let(:customers_counter) { 2 }
      let(:trips_counter) { 3 }
      let(:products_counter) { 4 }

      before do
        products_counter.times { create(:product) }
        trips_counter.times { create(:trip) }
        customers_counter.times { create(:customer) }
        shipments_counter.times { create(:shipment, shipment_number: 1, status: SHIPMENT_SAVED_STATUS, registered_at: Time.zone.now) }
        visit root_path
      end

      scenario 'I can visit dashboard page if login' do
        expect(page).to have_content 'Hola, Test User'
        expect(page).to have_content 'Este es un resumen general de la operación.'
        expect(page).to have_content 'Información registrada en los últimos 30 dias'
        expect(page).to have_content trips_counter
        expect(page).to have_content 'Viajes activos'
        expect(page).to have_content  shipments_counter
        expect(page).to have_content 'Envios registrados'
        expect(page).to have_content customers_counter + shipments_counter
        expect(page).to have_content 'Clientes registrados'
        expect(page).to have_content products_counter
        expect(page).to have_content 'Nuevos productos'
        expect(page).to have_content 'Accesos rápidos'
        expect(page).to have_content 'Selecciona una tarjeta para ir directo a esa sección'
        expect(page).to have_content 'Ver viajes programados en curso'
        expect(page).to have_content 'Registrar un nuevo envio'
        expect(page).to have_content 'Dar de alta un nuevo cliente'
        expect(page).to have_content 'Agregar un nuevo producto'
      end
    end

    scenario 'I can visit shipments page' do
      click_on 'Envios'

      expect(page).to have_current_path(shipments_path)

      within '#page-nav' do
        expect(page).to have_content 'Envios'
      end
    end

    scenario 'I can visit trips page' do
      click_on 'Viajes'

      expect(page).to have_current_path(trips_path)

      within '#page-nav' do
        expect(page).to have_content 'Viajes'
      end
    end

    scenario 'I can visit shipping labels page' do
      click_on 'Guias de rastreo'

      expect(page).to have_current_path(shipping_labels_path)

      within '#page-nav' do
        expect(page).to have_content 'Guias de rastreo'
      end
    end

    scenario 'I can visit package statuses page' do
      click_on 'Estatus de paquetes'

      expect(page).to have_current_path(packages_statuses_path)

      within '#page-nav' do
        expect(page).to have_content 'Estatus de paquetes'
      end
    end

    scenario 'I can visit customers page' do
      click_on 'Clientes'

      expect(page).to have_current_path(customers_path)

      within '#page-nav' do
        expect(page).to have_content 'Clientes'
      end
    end

    scenario 'I can visit recipients page' do
      click_on 'Destinos'

      expect(page).to have_current_path(recipients_path)

      within '#page-nav' do
        expect(page).to have_content 'Destinos'
      end
    end

    scenario 'I can visit products page' do
      click_on 'Productos'

      expect(page).to have_current_path(products_path)

      within '#page-nav' do
        expect(page).to have_content 'Productos'
      end
    end

    scenario 'I can visit expenses page' do
      click_on 'Gastos'

      expect(page).to have_current_path(expenses_path)

      within '#page-nav' do
        expect(page).to have_content 'Gastos'
      end
    end

    scenario 'I can visit expenses page' do
      click_on 'Reportes'

      expect(page).to have_current_path(reports_path)

      within '#page-nav' do
        expect(page).to have_content 'Reportes'
      end
    end
  end
end
