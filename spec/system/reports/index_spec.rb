# frozen_string_literal: true

require 'system_helper'

RSpec.describe 'Reports - Index', type: :system do
  let(:user) { create(:user) }
  let(:user_employee) { create(:user, :as_employee) }

  def report_card(title)
    find('.section-container', text: title)
  end

  context 'as an unauthenticated user' do
    scenario 'I do not have access to the reports page' do
      visit reports_path

      expect(page).not_to have_current_path(reports_path)
      expect(page).not_to have_content 'Información sobre reporte de ventas del negocio'
    end
  end

  context 'as an employee without reports permission' do
    before do
      sign_in_as(user_employee)
      user_employee.user_permissions.find_by(name: REPORTS_READ).destroy
    end

    scenario 'I do not have access to the reports page' do
      visit reports_path

      expect(page).not_to have_current_path(reports_path)
      expect(page).not_to have_content 'Información sobre reporte de ventas del negocio'
    end

    scenario 'I do not see the reports link in the sidebar' do
      visit root_path

      within '#sidebar-menu' do
        expect(page).not_to have_link 'Reportes'
      end
    end
  end

  context 'as a user with reports permission' do
    before do
      sign_in_as(user)
      visit reports_path
    end

    scenario 'I reach the reports page from the sidebar' do
      visit root_path

      within '#sidebar-menu' do
        click_on 'Reportes'
      end

      expect(page).to have_current_path(reports_path)
    end

    scenario 'I see the reports page' do
      within '#page-nav' do
        expect(page).to have_content 'Reportes'
      end

      within '#page-content' do
        expect(page).to have_content 'Reportes'
        expect(page).to have_content 'Información sobre reporte de ventas del negocio'
      end
    end

    scenario 'I see the available reports' do
      expect(report_card('Ventas por usuario')).to have_content 'Ventas diarias realizadas por cada usuario'
      expect(report_card('Reporte de viajes')).to have_content 'Información sobre los viajes realizados en el negocio'
    end

    scenario 'I open the user sales report' do
      within(report_card('Ventas por usuario')) { click_on 'Ir' }

      expect(page).to have_current_path(reports_user_sales_path)
    end

    scenario 'I open the trips report' do
      within(report_card('Reporte de viajes')) { click_on 'Ir' }

      expect(page).to have_current_path(reports_trips_path)
    end
  end
end
