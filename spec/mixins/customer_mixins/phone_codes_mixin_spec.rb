require 'rails_helper'

RSpec.describe CustomersMixins::PhoneCodesMixin do
  describe 'constants' do
    it 'defines CUSTOMER_UNITED_STATES_PHONE_CODE as 1' do
      expect(CUSTOMER_UNITED_STATES_PHONE_CODE).to eq('1')
    end

    it 'defines CUSTOMER_MEXICO_PHONE_CODE as 521' do
      expect(CUSTOMER_MEXICO_PHONE_CODE).to eq('521')
    end

    it 'includes both codes in ALL_CUSTOMER_PHONE_CODE, in order' do
      expect(ALL_CUSTOMER_PHONE_CODE).to eq(
        [CUSTOMER_UNITED_STATES_PHONE_CODE, CUSTOMER_MEXICO_PHONE_CODE]
      )
    end

    it 'maps each code to its country in CUSTOMER_PHONE_CODES_OPTIONS' do
      expect(CUSTOMER_PHONE_CODES_OPTIONS).to eq(
        {
          CUSTOMER_UNITED_STATES_PHONE_CODE => 'Estados Unidos / Canadá',
          CUSTOMER_MEXICO_PHONE_CODE => 'México'
        }
      )
    end

    it 'freezes all constants' do
      expect(CUSTOMER_UNITED_STATES_PHONE_CODE).to be_frozen
      expect(CUSTOMER_MEXICO_PHONE_CODE).to be_frozen
      expect(ALL_CUSTOMER_PHONE_CODE).to be_frozen
      expect(CUSTOMER_PHONE_CODES_OPTIONS).to be_frozen
    end
  end
end
