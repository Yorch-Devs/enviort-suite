module RecipientsQueries
  class SearchRecipients < BaseQuery
    MAX_RECIPIENTS_TO_SHOW = 10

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

      def by_zip_code(zip_code)
        return self if zip_code.blank?

        zip_code_sanitized = ActiveRecord::Base.sanitize_sql_like(zip_code)
        where('zip_code ILIKE ?', "#{zip_code_sanitized}%")
      end
    end

    def initialize(options = {})
      @name     = options[:name]
      @phone    = options[:phone]
      @zip_code = options[:zip_code]
    end

    def call
      Recipient
        .extending(Scopes)
        .by_name(@name)
        .by_phone(@phone)
        .by_zip_code(@zip_code)
        .order(name: :asc)
        .limit(MAX_RECIPIENTS_TO_SHOW)
    end
  end
end
