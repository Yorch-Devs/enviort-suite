# frozen_string_literal: true

class ApplicationMailer < ActionMailer::Base
  default from: "Paqueteria Martinez Memphis <#{Rails.application.credentials.dig(:resend, :email_from)}>"
  layout 'mailer'
end
