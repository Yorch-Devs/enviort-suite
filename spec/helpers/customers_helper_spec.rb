require 'rails_helper'

RSpec.describe CustomersHelper, type: :helper do
  describe '#customer_phone_codes_options' do
    it 'returns an array of country and code pairs' do
      expect(helper.customer_phone_codes_options).to eq(
        [
          ['Estados Unidos / Canadá (+1)', '1'],
          ['México (+521)', '521']
        ]
      )
    end

    it 'sorts the options alphabetically by country name' do
      countries = helper.customer_phone_codes_options.map(&:first)
      expect(countries).to eq(countries.sort)
    end

    it 'returns the code as a string' do
      helper.customer_phone_codes_options.each do |_, code|
        expect(code).to be_a(String)
      end
    end

    it 'includes all phone codes from the mixin' do
      codes = helper.customer_phone_codes_options.map(&:last)
      expect(codes).to match_array(ALL_CUSTOMER_PHONE_CODE)
    end
  end
end
