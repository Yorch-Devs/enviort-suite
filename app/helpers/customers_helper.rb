module CustomersHelper
  include CustomersMixins::PhoneCodesMixin

  def customer_phone_codes_options
    CUSTOMER_PHONE_CODES_OPTIONS
      .sort_by { |_, country| country }
      .map { |code, country| ["#{country} (+#{code})", code.to_s] }
  end
end
