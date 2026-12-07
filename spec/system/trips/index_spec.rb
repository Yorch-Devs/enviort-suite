# frozen_string_literal: true

require 'system_helper'

RSpec.describe 'Trips - Index', type: :system do
  let(:user) { create(:user) }
  let(:user_employee) { create(:user, :as_employee) }
  let(:user_system) { create(:user, :as_system) }
  let(:trip) { create(:trip) }

  context 'as an unauthenticated user' do
    scenario 'I do not have access to trips_path' do
      visit trips_path
      expect(page).not_to have_current_path(trips_path)
      expect(page).not_to have_content 'Lista de viajes.'
      expect(page).not_to have_content 'Lista de viajes registrados en la plataforma'
    end
  end

  context 'as an employee without trips_permission' do
    scenario 'I do not have access to trips_path' do
      sign_in_as(user_employee)
      user_employee.user_permissions.find_by(name: TRIPS_READ).destroy

      visit trips_path
      expect(page).not_to have_current_path(trips_path)
      expect(page).not_to have_content 'Lista de viajes.'
      expect(page).not_to have_content 'Lista de viajes registrados en la plataforma'
    end
  end

  context 'as employee' do
    before do
      sign_in_as(user_employee)
      visit trips_path
    end

    scenario 'I have access to trips index page' do
      expect(page).to have_current_path(trips_path)

      within '#page-nav' do
        expect(page).to have_content 'Viajes'
      end

      within '#page-content' do
        expect(page).to have_content 'Viajes'
        expect(page).to have_content 'Viajes registrados en la plataforma'
        expect(page).to have_content 'Fecha del viaje'
      end
    end

    scenario 'I visit trips new page' do
      click_on 'Añadir viaje'
      expect(page).to have_content 'Nuevo viaje'
    end

    scenario 'I see the trips added' do
      trip.reload
      visit trips_path

      expect(page).to have_content trip.date_readable
    end
  end

  context 'as employee without permissions' do
    before do
      user_employee.user_permissions.destroy_all
      sign_in_as(user_employee)
      visit trips_path
    end

    scenario 'I do not have access to trips index page' do
      expect(page).not_to have_content 'Lista de viajes.'
      expect(page).to have_content 'No tienes permisos para acceder a este apartado'
    end
  end

  context 'as owner' do
    before do
      sign_in_as(user)
      visit trips_path
    end

    scenario 'I have access to trips index page' do
      expect(page).to have_current_path(trips_path)

      within '#page-nav' do
        expect(page).to have_content 'Viajes'
      end

      within '#page-content' do
        expect(page).to have_content 'Viajes'
        expect(page).to have_content 'Viajes registrados en la plataforma'
        expect(page).to have_content 'Fecha del viaje'
      end
    end

    scenario 'I visit trips new page' do
      click_on 'Añadir viaje'
      expect(page).to have_content 'Nuevo viaje'
    end

    scenario 'I see the trips added' do
      trip.reload
      visit trips_path

      expect(page).to have_content trip.date_readable
    end
  end

  context 'as owner without permissions' do
    before do
      user.user_permissions.destroy_all
      sign_in_as(user)
      visit trips_path
    end

    scenario 'I do not have access to trips index page' do
      expect(page).not_to have_content 'Lista de viajes.'
      expect(page).to have_content 'No tienes permisos para acceder a este apartado'
    end
  end

  context 'as system' do
    before do
      sign_in_as(user_system)
      visit trips_path
    end

    scenario 'I have access to trips index page' do
      expect(page).to have_current_path(trips_path)

      within '#page-nav' do
        expect(page).to have_content 'Viajes'
      end

      within '#page-content' do
        expect(page).to have_content 'Viajes'
        expect(page).to have_content 'Viajes registrados en la plataforma'
        expect(page).to have_content 'Fecha del viaje'
      end
    end

    scenario 'I visit trips new page' do
      click_on 'Añadir viaje'
      expect(page).to have_content 'Nuevo viaje'
    end

    scenario 'I see the trips added' do
      trip.reload
      visit trips_path

      expect(page).to have_content trip.date_readable
    end
  end

  context 'as system without permissions' do
    before do
      user_system.user_permissions.destroy_all
      sign_in_as(user_system)
      visit trips_path
    end

    scenario 'I do not have access to trips index page' do
      expect(page).not_to have_content 'Lista de viajes.'
      expect(page).to have_content 'No tienes permisos para acceder a este apartado'
    end
  end
end
