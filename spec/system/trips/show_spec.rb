# frozen_string_literal: true

require 'system_helper'

RSpec.describe 'Trips - Show', type: :system do
  let(:user) { create(:user) }
  let(:user_employee) { create(:user, :as_employee) }
  let(:user_system) { create(:user, :as_system) }
  let(:trip) { create(:trip) }

  context 'as employee' do
    before do
      sign_in_as(user_employee)
      visit trip_path(trip)
    end

    scenario 'I have access to trip show page' do
      expect(page).to have_content trip.date_readable
      expect(page).to have_content 'Información detallada del viaje'
      expect(page).to have_content 'Total de envíos'
      expect(page).to have_content 'Envíos registrados'
      expect(page).to have_content 'Envíos pendientes'
      expect(page).to have_content 'Paquetes registrados'
      expect(page).to have_content 'No. envio'
      expect(page).to have_content 'Estatus'
      expect(page).to have_content 'Cliente'
      expect(page).to have_content 'Destino'
      expect(page).to have_content 'Creado por'
      expect(page).to have_content 'Fecha de registro'
      expect(page).to have_content 'Eliminar viaje'
      expect(page).to have_content 'Esta acción no se puede deshacer. Se eliminará este viaje de forma permanente.'
    end

    scenario 'I can visit edit trip page' do
      click_on 'Editar viaje'
      path = edit_trip_path(trip)
      expect(page).to have_current_path(path)

      within '#page-nav' do
        expect(page).to have_content 'Editar viaje'
      end

      within '#page-content' do
        expect(page).to have_content 'Editar viaje'
        expect(page).to have_content 'Actualiza la fecha del viaje'
      end
    end

    scenario 'I can delete a trip without shipments' do
      accept_prompt do
        find(:link_or_button,'Eliminar viaje').trigger('click')
      end
      expect(page).to have_content 'Viaje ha sido eliminado existosamente.'
    end

    scenario 'I see shipments details from a trip without counting shipments' do
      customer = create(:customer)
      recipient = create(:recipient)

      create(:expense, trip:)
      create(:expense, trip:, title: 'Wages', amount: 1000.0)
      create(:shipment, user: user_employee, trip:, customer:, recipient:)
      shipment1 = create(:shipment, user: user_employee, trip:, customer:, recipient:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1)
      shipment2 = create(:shipment, user: user_employee, trip:, customer:, recipient:, status: SHIPMENT_SAVED_STATUS, shipment_number: 2)
      create(:package, shipment: shipment1)
      create(:package, shipment: shipment2, name: 'Laptop', price: 2_000)

      visit trip_path(trip)

      within '#report-summary' do
        expect(page).not_to have_content '3'
        expect(page).not_to have_content '2'
        expect(page).not_to have_content '1'
        expect(page).to have_content '--'
      end

      expect(page).to have_content shipment1.shipment_number_readable
      expect(page).to have_content shipment1.customer_name
      expect(page).to have_content shipment1.recipient_name
      expect(page).to have_content shipment1.user_name
      expect(page).to have_content shipment2.shipment_number_readable
      expect(page).to have_content shipment2.customer_name
      expect(page).to have_content shipment2.recipient_name
      expect(page).to have_content shipment2.user_name
      expect(page).not_to have_content 'Eliminar viaje'
      expect(page).not_to have_content 'Esta acción no se puede deshacer. Se eliminará este viaje de forma permanente.'
    end
  end

  context 'as owner' do
    before do
      sign_in_as(user)
      visit trip_path(trip)
    end

    scenario 'I have access to trip show page' do
      expect(page).to have_content trip.date_readable
      expect(page).to have_content 'Información detallada del viaje'
      expect(page).to have_content 'Total de envíos'
      expect(page).to have_content 'Envíos registrados'
      expect(page).to have_content 'Envíos pendientes'
      expect(page).to have_content 'Paquetes registrados'
      expect(page).to have_content 'No. envio'
      expect(page).to have_content 'Estatus'
      expect(page).to have_content 'Cliente'
      expect(page).to have_content 'Destino'
      expect(page).to have_content 'Creado por'
      expect(page).to have_content 'Fecha de registro'
      expect(page).to have_content 'Eliminar viaje'
      expect(page).to have_content 'Esta acción no se puede deshacer. Se eliminará este viaje de forma permanente.'
    end

    scenario 'I can visit edit trip page' do
      click_on 'Editar viaje'
      path = edit_trip_path(trip)
      expect(page).to have_current_path(path)

      within '#page-nav' do
        expect(page).to have_content 'Editar viaje'
      end

      within '#page-content' do
        expect(page).to have_content 'Editar viaje'
        expect(page).to have_content 'Actualiza la fecha del viaje'
      end
    end

    scenario 'I can delete a trip without shipments' do
      accept_prompt do
        find(:link_or_button,'Eliminar viaje').trigger('click')
      end
      expect(page).to have_content 'Viaje ha sido eliminado existosamente.'
    end

    scenario 'I see shipments details from a trip' do
      customer = create(:customer)
      recipient = create(:recipient)

      create(:expense, trip:)
      create(:expense, trip:, title: 'Wages', amount: 1000.0)
      create(:shipment, user:, trip:, customer:, recipient:)
      shipment1 = create(:shipment, user:, trip:, customer:, recipient:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1)
      shipment2 = create(:shipment, user:, trip:, customer:, recipient:, status: SHIPMENT_SAVED_STATUS, shipment_number: 2)
      create(:package, shipment: shipment1)
      create(:package, shipment: shipment2, name: 'Laptop', price: 2_000)

      visit trip_path(trip)

      within '#report-summary' do
        expect(page).to have_content '3'
        expect(page).to have_content '2'
        expect(page).to have_content '1'
      end

      expect(page).to have_content shipment1.shipment_number_readable
      expect(page).to have_content shipment1.customer_name
      expect(page).to have_content shipment1.recipient_name
      expect(page).to have_content shipment1.user_name
      expect(page).to have_content shipment2.shipment_number_readable
      expect(page).to have_content shipment2.customer_name
      expect(page).to have_content shipment2.recipient_name
      expect(page).to have_content shipment2.user_name
      expect(page).not_to have_content 'Eliminar viaje'
      expect(page).not_to have_content 'Esta acción no se puede deshacer. Se eliminará este viaje de forma permanente.'
    end
  end

  context 'as system' do
    before do
      sign_in_as(user_system)
      visit trip_path(trip)
    end

    scenario 'I have access to trip show page' do
      expect(page).to have_content trip.date_readable
      expect(page).to have_content 'Información detallada del viaje'
      expect(page).to have_content 'Total de envíos'
      expect(page).to have_content 'Envíos registrados'
      expect(page).to have_content 'Envíos pendientes'
      expect(page).to have_content 'Paquetes registrados'
      expect(page).to have_content 'No. envio'
      expect(page).to have_content 'Estatus'
      expect(page).to have_content 'Cliente'
      expect(page).to have_content 'Destino'
      expect(page).to have_content 'Creado por'
      expect(page).to have_content 'Fecha de registro'
      expect(page).to have_content 'Eliminar viaje'
      expect(page).to have_content 'Esta acción no se puede deshacer. Se eliminará este viaje de forma permanente.'
    end

    scenario 'I can visit edit trip page' do
      click_on 'Editar viaje'
      path = edit_trip_path(trip)
      expect(page).to have_current_path(path)

      within '#page-nav' do
        expect(page).to have_content 'Editar viaje'
      end

      within '#page-content' do
        expect(page).to have_content 'Editar viaje'
        expect(page).to have_content 'Actualiza la fecha del viaje'
      end
    end

    scenario 'I can delete a trip without shipments' do
      accept_prompt do
        find(:link_or_button,'Eliminar viaje').trigger('click')
      end
      expect(page).to have_content 'Viaje ha sido eliminado existosamente.'
    end

    scenario 'I see shipments details from a trip' do
      customer = create(:customer)
      recipient = create(:recipient)

      create(:expense, trip:)
      create(:expense, trip:, title: 'Wages', amount: 1000.0)
      create(:shipment, user: user_system, trip:, customer:, recipient:)
      shipment1 = create(:shipment, user: user_system, trip:, customer:, recipient:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1)
      shipment2 = create(:shipment, user: user_system, trip:, customer:, recipient:, status: SHIPMENT_SAVED_STATUS, shipment_number: 2)
      create(:package, shipment: shipment1)
      create(:package, shipment: shipment2, name: 'Laptop', price: 2_000)

      visit trip_path(trip)

      within '#report-summary' do
        expect(page).to have_content '3'
        expect(page).to have_content '2'
        expect(page).to have_content '1'
      end

      expect(page).to have_content shipment1.shipment_number_readable
      expect(page).to have_content shipment1.customer_name
      expect(page).to have_content shipment1.recipient_name
      expect(page).to have_content shipment1.user_name
      expect(page).to have_content shipment2.shipment_number_readable
      expect(page).to have_content shipment2.customer_name
      expect(page).to have_content shipment2.recipient_name
      expect(page).to have_content shipment2.user_name
      expect(page).not_to have_content 'Eliminar viaje'
      expect(page).not_to have_content 'Esta acción no se puede deshacer. Se eliminará este viaje de forma permanente.'
    end
  end

  context 'as owner without permissions' do
    before do
      user.user_permissions.destroy_all
      sign_in_as(user)
    end

    scenario 'I do not have access to trip show page' do
      path = trip_path(trip)
      visit path
      expect(page).not_to have_current_path(path)
    end
  end

  context 'as employee without permissions' do
    before do
      user_employee.user_permissions.destroy_all
      sign_in_as(user_employee)
    end

    scenario 'I do not have access to trip show page' do
      path = trip_path(trip)
      visit path
      expect(page).not_to have_current_path(path)
    end
  end

  context 'as system without permissions' do
    before do
      user_system.user_permissions.destroy_all
      sign_in_as(user_system)
    end

    scenario 'I do not have access to trip show page' do
      path = trip_path(trip)
      visit path
      expect(page).not_to have_current_path(path)
    end
  end
end
