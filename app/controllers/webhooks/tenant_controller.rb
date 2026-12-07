module Webhooks
  class TenantController < ApplicationController
    skip_before_action :verify_authenticity_token
    before_action :authenticate_api_key!

    def event
      event_handler = WebhookServices::EventHandler.new(event_handler_params)
      event_handler.call
      render json: { message: 'Event received' }, status: :ok
    end

    private

    def authenticate_api_key!
      bearer_token = request.headers['Authorization']
      return invalid_response if bearer_token.blank?

      api_key = bearer_token.to_s.split(' ').last
      expected_api_key = Rails.application.credentials.dig(:app, :webhook, :api_key)

      return invalid_response if api_key.blank? || expected_api_key.blank?
      ActiveSupport::SecurityUtils.secure_compare(api_key, expected_api_key) ? nil : invalid_response
    end

    def event_handler_params
      params
        .require(:tenant)
        .permit(:event, payload: {})
    end

    def invalid_response
      render json: { error: 'Invalid API key' }, status: :unauthorized
    end
  end
end
