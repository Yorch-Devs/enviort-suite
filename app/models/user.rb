# frozen_string_literal: true

class User < ApplicationRecord
  include UsersMixins::RolesMixin

  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :user_permissions, dependent: :destroy
  has_many :shipments, dependent: :destroy

  enum role: ALL_USER_ROLES

  def can?(permission)
    permissions.include?(permission)
  end

  def permissions
    @permissions ||= user_permissions.pluck(:name)
  end

  def no_shipments_registered?
    !shipments_registered.exists?
  end

  def total_shipments_registered_count
    @total_shipments_registered_count ||= shipments_registered.count
  end

  def total_permissions_counter
    permissions.count
  end

  private

  def shipments_registered
    @shipments_registered ||= shipments
                              .registered
                              .includes(:customer, :trip, :user)
                              .order(created_at: :desc)
  end
end
