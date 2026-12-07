module CustomersMixins
  module PhoneCodesMixin
    CUSTOMER_UNITED_STATES_PHONE_CODE = '1'.freeze
    CUSTOMER_MEXICO_PHONE_CODE        = '521'.freeze

    ALL_CUSTOMER_PHONE_CODE = [
      CUSTOMER_UNITED_STATES_PHONE_CODE,
      CUSTOMER_MEXICO_PHONE_CODE
    ].freeze

    CUSTOMER_PHONE_CODES_OPTIONS = {
      CUSTOMER_UNITED_STATES_PHONE_CODE => 'Estados Unidos / Canadá',
      CUSTOMER_MEXICO_PHONE_CODE => 'México'
    }.freeze
  end
end
