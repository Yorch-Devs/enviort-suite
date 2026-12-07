class PagesController < AuthenticatedController
  skip_before_action :tenant_active?

  def tenant_suspended
    redirect_to root_path if tenant_system.accessible?
  end
end
