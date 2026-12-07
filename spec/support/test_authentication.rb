# frozen_string_literal: true

module TestAuthentication
  def sign_in_as(user)
    visit login_path
    fill_in 'session_forms_create_session[email]', with: user.email
    fill_in 'session_forms_create_session[password]', with: user.password
    click_on 'Iniciar sesión'
  end
end
