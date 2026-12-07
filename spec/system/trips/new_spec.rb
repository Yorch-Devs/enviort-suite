# frozen_string_literal: true

require 'system_helper'

RSpec.describe 'Trips - New', type: :system do
  let(:user) { create(:user) }
  let(:user_employee) { create(:user, :as_employee) }
  let(:user_system) { create(:user, :as_system) }
  let(:trip) { create(:trip) }

  context 'as owner without permissions' do
    before do
      user_employee.user_permissions.destroy_all
      sign_in_as(user_employee)
    end

    scenario 'I do not have access to add new trips' do
      visit new_trip_path
      expect(page).not_to have_current_path(new_trip_path)
    end
  end

  context 'as an employee' do
    before do
      sign_in_as(user_employee)
      visit new_trip_path
    end

    scenario 'I have access to add new trips' do
      expect(page).to have_current_path(new_trip_path)

      within '#page-nav' do
        expect(page).to have_content 'Nuevo viaje'
      end

      within '#page-content' do
        expect(page).to have_content 'Nuevo viaje'
        expect(page).to have_content 'Agrega la fecha de tu nueva viaje'
      end
    end

    scenario 'I see form errors if fields are blank' do
      click_on 'Guardar'
      expect(page).to have_content 'La fecha no debe estar en blanco'
    end

    scenario 'I see form errors if date has been taken' do
      fill_in 'trip[date]', with: trip.date
      click_on 'Guardar'
      expect(page).to have_content 'La fecha ya ha sido registrado'
    end

    scenario 'I can create a trip' do
      fill_in 'trip[date]', with: trip.date + 15.days

      expect { click_on 'Guardar' }.to change { Trip.count }.by(1)
      expect(page).to have_content 'Viaje ha sido creado existosamente'
    end
  end

  context 'as owner' do
    before do
      sign_in_as(user)
      visit new_trip_path
    end

    scenario 'I have access to add new trips' do
      expect(page).to have_current_path(new_trip_path)

      within '#page-nav' do
        expect(page).to have_content 'Nuevo viaje'
      end

      within '#page-content' do
        expect(page).to have_content 'Nuevo viaje'
        expect(page).to have_content 'Agrega la fecha de tu nueva viaje'
      end
    end

    scenario 'I see form errors if fields are blank' do
      click_on 'Guardar'
      expect(page).to have_content 'La fecha no debe estar en blanco'
    end

    scenario 'I see form errors if date has been taken' do
      fill_in 'trip[date]', with: trip.date
      click_on 'Guardar'
      expect(page).to have_content 'La fecha ya ha sido registrado'
    end

    scenario 'I can create a trip' do
      fill_in 'trip[date]', with: trip.date + 15.days

      expect { click_on 'Guardar' }.to change { Trip.count }.by(1)
      expect(page).to have_content 'Viaje ha sido creado existosamente'
    end
  end

  context 'as owner without permissions' do
    before do
      user.user_permissions.destroy_all
      sign_in_as(user)
    end

    scenario 'I do not have access to add new trips' do
      visit new_trip_path
      expect(page).not_to have_current_path(new_trip_path)
    end
  end

  context 'as system without permissions' do
    before do
      user_system.user_permissions.destroy_all
      sign_in_as(user_system)
    end

    scenario 'I do not have access to add new trips' do
      visit new_trip_path
      expect(page).not_to have_current_path(new_trip_path)
    end
  end

  context 'as system' do
    before do
      sign_in_as(user_system)
      visit new_trip_path
    end

    scenario 'I have access to add new trips' do
      expect(page).to have_current_path(new_trip_path)

      within '#page-nav' do
        expect(page).to have_content 'Nuevo viaje'
      end

      within '#page-content' do
        expect(page).to have_content 'Nuevo viaje'
        expect(page).to have_content 'Agrega la fecha de tu nueva viaje'
      end
    end

    scenario 'I see form errors if fields are blank' do
      click_on 'Guardar'
      expect(page).to have_content 'La fecha no debe estar en blanco'
    end

    scenario 'I see form errors if date has been taken' do
      fill_in 'trip[date]', with: trip.date
      click_on 'Guardar'
      expect(page).to have_content 'La fecha ya ha sido registrado'
    end

    scenario 'I can create a trip' do
      fill_in 'trip[date]', with: trip.date + 15.days
      click_on 'Guardar'
      expect(page).to have_content 'Viaje ha sido creado existosamente'
    end
  end
end
