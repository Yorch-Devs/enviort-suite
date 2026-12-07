# frozen_string_literal: true

require 'system_helper'

RSpec.describe 'Shipments - Index', type: :system do
  let(:user) { create(:user) }
  let(:user_employee) { create(:user, :as_employee) }
  let(:user_system) { create(:user, :as_system) }

  context 'as an unauthenticated user' do
    scenario 'I do not have access to shipments_path' do
      visit shipments_path
      expect(page).not_to have_current_path(shipments_path)
      expect(page).not_to have_content 'Lista de envios.'
      expect(page).not_to have_content 'Lista de envios registrados para el viaje: --'
    end
  end

  context 'as an employee without shipments_permission' do
    scenario 'I do not have access to shipments_path' do
      sign_in_as(user_employee)
      user_employee.user_permissions.find_by(name: SHIPMENTS_READ).destroy

      visit shipments_path
      expect(page).not_to have_current_path(shipments_path)
      expect(page).not_to have_content 'Lista de envios.'
      expect(page).not_to have_content 'Lista de envios registrados para el viaje: --'
    end
  end

  context 'as employee' do
    before do
      sign_in_as(user_employee)
      visit shipments_path
    end

    scenario 'I can visit shipments index page' do
      expect(page).to have_current_path(shipments_path)

      within '#page-nav' do
        expect(page).to have_content 'Envios'
      end

      within '#page-content' do
        expect(page).to have_content 'Envios'
        expect(page).to have_content 'Lista de envios registrados para el viaje: --'
        expect(page).to have_content 'No. de envio'
        expect(page).to have_content 'Estatus'
        expect(page).to have_content 'Cliente'
        expect(page).to have_content 'Destino'
        expect(page).to have_content 'Creado por'
        expect(page).to have_content 'Fecha de registro'
      end
    end

    scenario 'I can not visit add shipment without trips created' do
      click_on 'Añadir envio'
      expect(page).to have_content 'Se necesita un viaje registrado para crear un envio'
    end

    scenario 'I create a shipment when clicking on adding shipment' do
      create(:trip)
      visit shipments_path

      expect { click_on 'Añadir envio' }.to change { Shipment.count }.by(1)
      shipment = Shipment.last

      expect(shipment.shipment_number).to be_nil
      expect(page).to have_content 'Detalles del envio'
    end
  end

  context 'as owner' do
    before do
      sign_in_as(user)
      visit shipments_path
    end

    scenario 'I can visit shipments index page' do
      expect(page).to have_current_path(shipments_path)

      within '#page-nav' do
        expect(page).to have_content 'Envios'
      end

      within '#page-content' do
        expect(page).to have_content 'Envios'
        expect(page).to have_content 'Lista de envios registrados para el viaje: --'
        expect(page).to have_content 'No. de envio'
        expect(page).to have_content 'Estatus'
        expect(page).to have_content 'Cliente'
        expect(page).to have_content 'Destino'
        expect(page).to have_content 'Creado por'
        expect(page).to have_content 'Fecha de registro'
      end
    end

    scenario 'I can not visit add shipment without trips created' do
      click_on 'Añadir envio'
      expect(page).to have_content 'Se necesita un viaje registrado para crear un envio'
    end

    scenario 'I create a shipment when clicking on adding shipment' do
      create(:trip)
      visit shipments_path

      expect { click_on 'Añadir envio' }.to change { Shipment.count }.by(1)
      shipment = Shipment.last

      expect(shipment.shipment_number).to be_nil
      expect(page).to have_content 'Detalles del envio'
    end
  end

  context 'as system' do
    before do
      sign_in_as(user_employee)
      visit shipments_path
    end

    scenario 'I can visit shipments index page' do
      expect(page).to have_current_path(shipments_path)

      within '#page-nav' do
        expect(page).to have_content 'Envios'
      end

      within '#page-content' do
        expect(page).to have_content 'Envios'
        expect(page).to have_content 'Lista de envios registrados para el viaje: --'
        expect(page).to have_content 'No. de envio'
        expect(page).to have_content 'Estatus'
        expect(page).to have_content 'Cliente'
        expect(page).to have_content 'Destino'
        expect(page).to have_content 'Creado por'
        expect(page).to have_content 'Fecha de registro'
      end
    end

    scenario 'I can not visit add shipment without trips created' do
      click_on 'Añadir envio'
      expect(page).to have_content 'Se necesita un viaje registrado para crear un envio'
    end

    scenario 'I create a shipment when clicking on adding shipment' do
      create(:trip)
      visit shipments_path

      expect { click_on 'Añadir envio' }.to change { Shipment.count }.by(1)
      shipment = Shipment.last

      expect(shipment.shipment_number).to be_nil
      expect(page).to have_content 'Detalles del envio'
    end
  end
end
