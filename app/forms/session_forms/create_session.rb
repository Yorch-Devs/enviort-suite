module SessionForms
  class CreateSession < BaseForm
    attribute :email,           :string
    attribute :password,        :string
    attribute :user_id,         :string

    validates :email, :password, presence: true
    validate :user_exists?, if: -> { email.present? }
    validate :password_valid?, if: -> { password.present? }

    def save
      valid? ? perform : false
    end

    private

    def perform
      self.user_id = user.id
    end

    def user
      @user ||= User.find_by(email:)
    end

    def user_exists?
      return if user

      errors.add(:email, :email_does_not_exist)
    end

    def password_valid?
      return if user&.valid_password?(password)

      errors.add(:password, :invalid_password)
    end
  end
end
