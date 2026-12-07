# frozen_string_literal: true

require 'system_helper'

RSpec.describe 'Login', type: :system do
  scenario 'I visit login page without signin in' do
    visit root_path
    expect(page).to have_content 'Inicia sesión para administrar tus envíos.'
    expect(page).to have_content 'Correo electrónico'
    expect(page).to have_content 'Contraseña'
    expect(page).to have_content '¿Olvidaste tu contraseña?'
    expect(page).to have_content "© #{Date.current.year} Paqueteria Martinez Memphis"
  end

  scenario 'I visit forgot password page from login' do
    visit login_path
    click_on '¿Olvidaste tu contraseña?'
    expect(page).to have_content 'Recuperar contraseña'
  end

  scenario 'I see form errors if fields are blank' do
    visit login_path
    click_on 'Iniciar sesión'
    expect(page).to have_content 'El correo electrónico no debe estar en blanco'
    expect(page).to have_content 'La contraseña no debe estar en blanco'
  end

  scenario 'I see form erros if email does not exist' do
    visit login_path
    fill_in 'session_forms_create_session[email]', with: 'dummy@gmail.com'
    click_on 'Iniciar sesión'
    expect(page).to have_content 'El correo electrónico no existe'
    expect(page).to have_content 'La contraseña no debe estar en blanco'
  end

  context 'with existing user' do
    let!(:user) { create(:user) }

    scenario 'I see form errors if password is invalid' do
      visit login_path
      fill_in 'session_forms_create_session[email]', with: user.email
      fill_in 'session_forms_create_session[password]', with: 'invalidPassword'
      click_on 'Iniciar sesión'
      expect(page).to have_content 'La contraseña es invalida'
    end

    scenario 'I can login successfully' do
      visit login_path
      fill_in 'session_forms_create_session[email]', with: user.email
      fill_in 'session_forms_create_session[password]', with: user.password
      click_on 'Iniciar sesión'
      expect(page).to have_content 'Dashboard'
    end

    scenario 'I can not visit login page when login successfully' do
      visit login_path
      fill_in 'session_forms_create_session[email]', with: user.email
      fill_in 'session_forms_create_session[password]', with: user.password
      click_on 'Iniciar sesión'
      visit login_path
      expect(page).not_to have_content 'Inicia sesión para administrar tus envíos.'
      expect(page).to have_content 'Dashboard'
    end
  end
end
