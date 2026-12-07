module SessionForms
  class ResetPassword < BaseForm
    MINIMUM_PASSWORD_LENGTH = 6

    attribute :reset_password_token,  :string
    attribute :password,              :string
    attribute :password_confirmation, :string
    attribute :user

    validates :password, :password_confirmation, :reset_password_token, :user, presence: true
    validates :password, length: { minimum: MINIMUM_PASSWORD_LENGTH }, if: -> { password.present? }
    validate :passwords_match, if: -> { password.present? && password_confirmation.present? }

    def save
      valid? ? perform : false
    end

    private

    def perform
      user.reset_password(password, password_confirmation)
    end

    def passwords_match
      return if password.eql? password_confirmation

      errors.add(:password_confirmation, :passwords_does_not_match)
    end
  end
end
