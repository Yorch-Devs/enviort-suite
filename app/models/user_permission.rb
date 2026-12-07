class UserPermission < ApplicationRecord
  include UserPermissionsMixins::PermissionsMixin

  belongs_to :user

  validates :name, inclusion: { in: ALL_PERMISSIONS }
end
