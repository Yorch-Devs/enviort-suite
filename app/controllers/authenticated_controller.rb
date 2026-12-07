# frozen_string_literal: true

# Authenticated controller used to handle web requests
class AuthenticatedController < ApplicationController
  include UserPermissionsMixins::PermissionsMixin

  before_action :authenticate_user
  before_action :tenant_active?
  helper_method :current_user, :owner_or_system?, :tenant_system

  def current_user
    @current_user ||= User.find(session[:user_id]) if session[:user_id]
  rescue ActiveRecord::RecordNotFound
    session[:user_id] = nil
  end

  def logged_in?
    !!current_user
  end

  protected

  def user_not_authorized
    redirect_to root_path, alert: 'No tienes permisos para acceder a este apartado'
  end

  private

  def authenticate_user
    redirect_to login_path unless logged_in?
  end

  def user_authenticated?
    redirect_to root_path if logged_in?
  end

  def owner_or_system?
    current_user.owner? || current_user.system?
  end

  def tenant_active?
    return if tenant_system.accessible?

    redirect_to tenant_suspended_path
  end

  def tenant_system
    @tenant_system ||= TenantSystem.first_or_create!
  end
end
