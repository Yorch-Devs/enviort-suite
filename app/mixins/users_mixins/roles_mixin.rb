module UsersMixins
  module RolesMixin
    USER_SYSTEM_ROLE   = 'system'.freeze
    USER_OWNER_ROLE    = 'owner'.freeze
    USER_EMPLOYEE_ROLE = 'employee'.freeze

    ALL_USER_ROLES = [
      USER_SYSTEM_ROLE,
      USER_OWNER_ROLE,
      USER_EMPLOYEE_ROLE
    ].freeze
  end
end
