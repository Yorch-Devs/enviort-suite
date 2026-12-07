class UserMailer < ApplicationMailer
  def forgot_password
    @user = params[:user]
    reset_password_token = @user.send(:set_reset_password_token)
    @reset_password_url = "#{ENV['APP_DOMAIN']}/session/reset_password/#{reset_password_token}"
    mail(to: @user.email, subject: 'Recuperar Contraseña - Paqueteria Martinez Memphis')
  end
end
