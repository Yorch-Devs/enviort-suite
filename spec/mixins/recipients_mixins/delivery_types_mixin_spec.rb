require 'rails_helper'

RSpec.describe RecipientsMixins::DeliveryTypesMixin do
  describe 'constants' do
    it 'includes both delivery types in ALL_RECIPIENT_DELIVERY_TYPES, in order' do
      expect(ALL_RECIPIENT_DELIVERY_TYPES).to eq(
        [RECIPIENTS_DELIVERY_TYPE_AS_HOME, RECIPIENTS_DELIVERY_TYPE_AS_PICK_UP]
      )
    end

    it 'freezes ALL_RECIPIENT_DELIVERY_TYPES' do
      expect(ALL_RECIPIENT_DELIVERY_TYPES).to be_frozen
    end
  end
end
