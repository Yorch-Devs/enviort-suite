module Admin
  class BaseAdminController < AuthenticatedController
    before_action :authorize_admin_user

    private

    def authorize_admin_user
      return if owner_or_system?

      user_not_authorized
    end
  end
end
