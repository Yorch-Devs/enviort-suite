module CustomersQueries
  class SearchCustomers < BaseQuery
    MAX_CUSTOMERS_TO_SHOW = 10

    module Scopes
      def by_name(name)
        return self if name.blank?

        name_sanitized = ActiveRecord::Base.sanitize_sql_like(name)
        where('name ILIKE ?', "#{name_sanitized}%")
      end

      def by_phone(phone)
        return self if phone.blank?

        phone_sanitized = ActiveRecord::Base.sanitize_sql_like(phone)
        where('phone ILIKE ?', "#{phone_sanitized}%")
      end
    end

    def initialize(options = {})
      @name   = options[:name]
      @phone  = options[:phone]
    end

    def call
      Customer
        .extending(Scopes)
        .by_name(@name)
        .by_phone(@phone)
        .order(name: :asc)
        .limit(MAX_CUSTOMERS_TO_SHOW)
    end
  end
end
