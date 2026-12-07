class ReportsController < AuthenticatedController
  before_action :authorize_user

  def index; end

  private

  def authorize_user
    return if current_user.can?(REPORTS_READ)

    user_not_authorized
  end
end
