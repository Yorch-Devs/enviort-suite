# app/controllers/reports/user_sales_controller.rb

module Reports
  class UserSalesController < BaseReportsController
    before_action :report_date
    before_action :user, only: :show

    def index
      @users = User.all.order(:name)
      @payments_grouped = PaymentsQueries::PaymentsGroupedByUser.new(shipments).call
      @shipments_grouped = ShipmentsQueries::ShipmentsGroupedByUser.new(shipments).call
    end

    def show
      @data = ReportsQueries::UsersSales::LoadShowData.new(load_show_data_params).call
    end

    private

    def user
      @user ||= User.find(params[:id])
    end

    def report_date
      @report_date = params[:date].present? ? Date.parse(params[:date]) : Date.current
    rescue Date::Error
      Date.current
    end

    def shipments
      @shipments ||= Shipment.registered_per_day(@report_date)
    end

    def load_show_data_params
      { user:, report_date: }
    end
  end
end
