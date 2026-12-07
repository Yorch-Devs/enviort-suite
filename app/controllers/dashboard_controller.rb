class DashboardController < AuthenticatedController
  def index
    @data = DashboardServices::LoadIndexData.new(today_date).call
  end

  private

  def today_date
    Time.zone.today
  end
end
