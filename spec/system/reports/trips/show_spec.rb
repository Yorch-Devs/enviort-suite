# frozen_string_literal: true

require 'system_helper'

RSpec.describe 'Reports - Trips - Show', type: :system do
  let(:user) { create(:user) }
  let(:user_employee) { create(:user, :as_employee) }
  let(:trip) { create(:trip) }

  def create_registered_shipment(number:, registered_at:, customer_name:, recipient_name:)
    create(
      :shipment,
      trip:,
      status: SHIPMENT_SAVED_STATUS,
      shipment_number: number,
      registered_at:,
      customer_name:,
      recipient_name:
    )
  end

  def card(label)
    find('p', text: label).find(:xpath, '..')
  end

  context 'as an unauthenticated user' do
    scenario 'I do not have access to the trip report' do
      visit reports_trip_path(trip)

      expect(page).not_to have_current_path(reports_trip_path(trip))
      expect(page).not_to have_content 'Información financiera detallada del viaje'
    end
  end

  context 'as an employee without reports permission' do
    scenario 'I do not have access to the trip report' do
      sign_in_as(user_employee)
      user_employee.user_permissions.find_by(name: REPORTS_READ).destroy

      visit reports_trip_path(trip)

      expect(page).not_to have_current_path(reports_trip_path(trip))
      expect(page).not_to have_content 'Información financiera detallada del viaje'
    end
  end

  context 'as a user with reports permission' do
    before { sign_in_as(user) }

    context 'when the trip has no registered shipments' do
      before { visit reports_trip_path(trip) }

      scenario 'I see the trip header and empty totals' do
        within '#page-nav' do
          expect(page).to have_content 'Reporte de ventas por viaje'
        end

        expect(page).to have_content trip.date_readable
        expect(card('Total vendido')).to have_content '$0.00 USD'
        expect(card('Total cobrado')).to have_content '$0.00 USD'
        expect(card('Total de gastos')).to have_content '$0.00 USD'
        expect(page).to have_content 'Sin envíos registrados'
      end

      scenario 'I go back to the trips report' do
        click_on 'Regresar'

        expect(page).to have_current_path(reports_trips_path)
      end
    end

    context 'when the trip has registered shipments' do
      let!(:registered) do
        create_registered_shipment(number: 1, registered_at: 2.days.ago, customer_name: 'Juan Pérez', recipient_name: 'María López')
      end

      before do
        create(:package, shipment: registered, price: 150)
        create(:package, shipment: registered, price: 50)
        create(:payment, shipment: registered, amount: 120)

        draft = create(:shipment, trip:, status: SHIPMENT_DRAFT_STATUS, customer_name: 'Cliente Borrador')
        create(:package, shipment: draft, price: 999)

        create(:expense, trip:, amount: 30)

        visit reports_trip_path(trip)
      end

      scenario 'I see the trip counters without draft shipments' do
        within(find('span', exact_text: 'Envíos').find(:xpath, '..')) do
          expect(page).to have_content '1'
        end

        within(find('span', exact_text: 'Paquetes').find(:xpath, '..')) do
          expect(page).to have_content '2'
        end
      end

      scenario 'I see the financial totals of the trip' do
        expect(card('Total vendido')).to have_content '$200.00 USD'
        expect(card('Total cobrado')).to have_content '$120.00 USD'
        expect(card('Total de gastos')).to have_content '$30.00 USD'
      end

      scenario 'I see the detail of each registered shipment' do
        within(find('tr.table-row-link', text: 'Juan Pérez')) do
          expect(page).to have_content registered.shipment_number_readable
          expect(page).to have_content registered.registered_at_readable
          expect(page).to have_content 'María López'
          expect(page).to have_content registered.user_name
          expect(page).to have_css('td', exact_text: '2')
          expect(page).to have_content '$200.00 USD'
          expect(page).to have_content '$120.00 USD'
        end
      end

      scenario 'I do not see draft shipments' do
        expect(page).not_to have_content 'Cliente Borrador'
        expect(page).not_to have_content '999'
      end

      scenario 'I see the newest registered shipments first' do
        create_registered_shipment(number: 2, registered_at: 1.hour.ago, customer_name: 'Ana Ruiz', recipient_name: 'Pedro Gómez')
        visit reports_trip_path(trip)

        customers = all('tr.table-row-link td:nth-child(3)').map { |cell| cell.text.strip }
        expect(customers).to eq(['Ana Ruiz', 'Juan Pérez'])
      end

      scenario 'I open a shipment from the detail table' do
        find('tr.table-row-link', text: 'Juan Pérez').click

        expect(page).to have_current_path(shipment_path(registered))
      end
    end
  end
end
