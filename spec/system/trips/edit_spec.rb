# frozen_string_literal: true

require 'system_helper'

RSpec.describe 'Trips - Edit', type: :system do
  let(:user) { create(:user) }
  let(:user_employee) { create(:user, :as_employee) }
  let(:user_system) { create(:user, :as_system) }
  let(:trip) { create(:trip) }

  context 'as employee' do
    before do
      sign_in_as(user_employee)
      visit edit_trip_path(trip)
    end

    scenario 'I have access to edit trips' do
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

    scenario 'I see form errors if fields are blank' do
      fill_in 'trip[date]', with: ''
      click_on 'Guardar'
      expect(page).to have_content 'La fecha no debe estar en blanco'
    end

    scenario 'I see form errors if date has been taken' do
      date_taken = Date.today + 10.days
      trip2 = create(:trip, date: date_taken)

      visit edit_trip_path(trip)
      fill_in 'trip[date]', with: trip2.date
      click_on 'Guardar'
      expect(page).to have_content 'La fecha ya ha sido registrado'
    end

    scenario 'I can edit a trip' do
      fill_in 'trip[date]', with: trip.date + 15.days
      expect { click_on 'Guardar' }.not_to change { Trip.count }
      expect(page).to have_content 'Viaje ha sido actualizado existosamente'
    end
  end

  context 'as employee without permissions' do
    before do
      user_employee.user_permissions.destroy_all
      sign_in_as(user_employee)
    end

    scenario 'I do not have access to add edit trips' do
      path = edit_trip_path(trip)
      visit path
      expect(page).not_to have_current_path(path)
    end
  end

  context 'as owner' do
    before do
      sign_in_as(user)
      visit edit_trip_path(trip)
    end

    scenario 'I have access to edit trips' do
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

    scenario 'I see form errors if fields are blank' do
      fill_in 'trip[date]', with: ''
      click_on 'Guardar'
      expect(page).to have_content 'La fecha no debe estar en blanco'
    end

    scenario 'I see form errors if date has been taken' do
      date_taken = Date.today + 10.days
      trip2 = create(:trip, date: date_taken)

      visit edit_trip_path(trip)
      fill_in 'trip[date]', with: trip2.date
      click_on 'Guardar'
      expect(page).to have_content 'La fecha ya ha sido registrado'
    end

    scenario 'I can edit a trip' do
      fill_in 'trip[date]', with: trip.date + 15.days
      expect { click_on 'Guardar' }.not_to change { Trip.count }
      expect(page).to have_content 'Viaje ha sido actualizado existosamente'
    end
  end

  context 'as owner without permissions' do
    before do
      user.user_permissions.destroy_all
      sign_in_as(user)
    end

    scenario 'I do not have access to add edit trips' do
      path = edit_trip_path(trip)
      visit path
      expect(page).not_to have_current_path(path)
    end
  end

  context 'as system' do
    before do
      sign_in_as(user_system)
      visit edit_trip_path(trip)
    end

    scenario 'I have access to edit trips' do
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

    scenario 'I see form errors if fields are blank' do
      fill_in 'trip[date]', with: ''
      click_on 'Guardar'
      expect(page).to have_content 'La fecha no debe estar en blanco'
    end

    scenario 'I see form errors if date has been taken' do
      date_taken = Date.today + 10.days
      trip2 = create(:trip, date: date_taken)

      visit edit_trip_path(trip)
      fill_in 'trip[date]', with: trip2.date
      click_on 'Guardar'
      expect(page).to have_content 'La fecha ya ha sido registrado'
    end

    scenario 'I can edit a trip' do
      fill_in 'trip[date]', with: trip.date + 15.days
      expect { click_on 'Guardar' }.not_to change { Trip.count }
      expect(page).to have_content 'Viaje ha sido actualizado existosamente'
    end
  end

  context 'as system without permissions' do
    before do
      user_system.user_permissions.destroy_all
      sign_in_as(user_system)
    end

    scenario 'I do not have access to add edit trips' do
      path = edit_trip_path(trip)
      visit path
      expect(page).not_to have_current_path(path)
    end
  end
end
