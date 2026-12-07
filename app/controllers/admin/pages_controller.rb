module Admin
  class PagesController < BaseAdminController
    skip_before_action :tenant_active?

    def index; end
  end
end
