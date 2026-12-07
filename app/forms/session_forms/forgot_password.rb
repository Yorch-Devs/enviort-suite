module SessionForms
  class ForgotPassword < BaseForm
    attribute :email, :string

    validates :email, presence: true
    validate :user_exists?, if: -> { email.present? }

    def save
      valid? ? perform : false
    end

    private

    def perform
      UserMailer.with(user:).forgot_password.deliver_later
    end

    def user
      @user ||= User.find_by(email:)
    rescue ActiveRecord::RecordNotFound
      false
    end

    def user_exists?
      return if user

      errors.add(:email, :email_does_not_exist)
    end
  end
end
