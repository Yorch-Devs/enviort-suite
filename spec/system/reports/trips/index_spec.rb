# frozen_string_literal: true

require 'system_helper'

RSpec.describe 'Reports - Trips - Index', type: :system do
  let(:user) { create(:user) }
  let(:user_employee) { create(:user, :as_employee) }
  let(:trip) { create(:trip) }

  def create_trip_data
    registered = create(:shipment, trip:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1, registered_at: Time.current)
    create(:package, shipment: registered, price: 150)
    create(:package, shipment: registered, price: 50)
    create(:payment, shipment: registered, amount: 120)

    draft = create(:shipment, trip:, status: SHIPMENT_DRAFT_STATUS)
    create(:package, shipment: draft, price: 999)

    create(:expense, trip:, amount: 30)
  end

  def trip_row
    find('tr.table-row-link', text: trip.date_readable)
  end

  context 'as an unauthenticated user' do
    scenario 'I do not have access to the trips report' do
      visit reports_trips_path

      expect(page).not_to have_current_path(reports_trips_path)
      expect(page).not_to have_content 'Información financiera de los viajes'
    end
  end

  context 'as an employee without reports permission' do
    scenario 'I do not have access to the trips report' do
      sign_in_as(user_employee)
      user_employee.user_permissions.find_by(name: REPORTS_READ).destroy

      visit reports_trips_path

      expect(page).not_to have_current_path(reports_trips_path)
      expect(page).not_to have_content 'Información financiera de los viajes'
    end
  end

  context 'as a user with reports permission' do
    before { sign_in_as(user) }

    scenario 'I reach the trips report from the reports page' do
      visit reports_path
      within(find('.section-container', text: 'Reporte de viajes')) { click_on 'Ir' }

      expect(page).to have_current_path(reports_trips_path)

      within '#page-nav' do
        expect(page).to have_content 'Reporte de viajes'
      end

      within '#page-content' do
        expect(page).to have_content 'Reporte de viajes'
        expect(page).to have_content 'Información financiera de los viajes'
        expect(page).to have_content 'Sin envíos registrados aún'
      end
    end

    scenario 'I see an empty message when there are no trips' do
      visit reports_trips_path

      expect(page).to have_content 'Sin envíos registrados aún'
    end

    scenario 'I see the totals of each trip without draft shipments' do
      create_trip_data
      visit reports_trips_path

      within(trip_row) do
        expect(page).to have_css('td', exact_text: '1')
        expect(page).to have_css('td', exact_text: '2')
        expect(page).to have_content '$200.00 USD'
        expect(page).to have_content '$120.00 USD'
        expect(page).to have_content '$30.00 USD'
        expect(page).not_to have_content '999'
      end
    end

    scenario 'I see the trips ordered by date descending' do
      older_trip = create(:trip, date: trip.date - 15.days)
      trip.reload

      visit reports_trips_path

      dates = all('tr.table-row-link td:first-child').map { |cell| cell.text.strip }
      expect(dates).to eq([trip.date_readable, older_trip.date_readable])
    end

    scenario 'I open the report of a trip' do
      create_trip_data
      visit reports_trips_path

      trip_row.click

      expect(page).to have_current_path(reports_trip_path(trip))
      expect(page).to have_content 'Información financiera detallada del viaje'
    end
  end
end
