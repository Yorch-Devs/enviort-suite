# frozen_string_literal: true

require 'system_helper'

RSpec.describe 'Forgot Password', type: :system do
  scenario 'I visit forgot password page without signin in' do
    visit forgot_password_path
    expect(page).to have_content 'Recuperar contraseña'
    expect(page).to have_content 'Ingresa tu correo electrónico y te enviaremos un enlace para restablecer tu contraseña.'
    expect(page).to have_content 'Correo electrónico'
    expect(page).to have_content '¿Ya recuerdas tu contraseña? Iniciar sesión'
    expect(page).to have_content "© #{Date.current.year} Paqueteria Martinez Memphis"
  end

  scenario 'I visit login page from forgot password page' do
    visit forgot_password_path
    click_on 'Iniciar sesión'
    expect(page).to have_content 'Inicia sesión para administrar tus envíos.'
  end

  scenario 'I see form errors if fields are blank' do
    visit forgot_password_path
    click_on 'Enviar enlace de recuperación'
    expect(page).to have_content 'El correo electrónico no debe estar en blanco'
  end

  scenario 'I see form erros if email does not exist' do
    visit forgot_password_path
    fill_in 'session_forms_forgot_password[email]', with: 'dummy@gmail.com'
    click_on 'Enviar enlace de recuperación'
    expect(page).to have_content 'El correo electrónico no existe'
  end

  context 'with existing user' do
    let!(:user) { create(:user) }

    scenario 'I can send email instructions when email is valid' do
      visit forgot_password_path
      fill_in 'session_forms_forgot_password[email]', with: user.email
      click_on 'Enviar enlace de recuperación'
      expect(page).to have_content 'Inicia sesión para administrar tus envíos.'
      expect(page).to have_content 'Las instrucciones de recuperación han sido enviadas'
    end

    scenario 'I can not visit login page when login successfully' do
      visit login_path
      fill_in 'session_forms_create_session[email]', with: user.email
      fill_in 'session_forms_create_session[password]', with: user.password
      click_on 'Iniciar sesión'
      visit forgot_password_path
      expect(page).not_to have_content 'Ingresa tu correo electrónico y te enviaremos un enlace para restablecer tu contraseña.'
      expect(page).to have_content 'Dashboard'
    end
  end
end
