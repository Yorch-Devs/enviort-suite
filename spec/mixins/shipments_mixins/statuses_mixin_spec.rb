require 'rails_helper'

RSpec.describe ShipmentsMixins::StatusesMixin do
  describe 'constants' do
    it 'includes all statuses in ALL_SHIPMENT_STATUSES, in order' do
      expect(ALL_SHIPMENT_STATUSES).to eq(
        [SHIPMENT_DRAFT_STATUS, SHIPMENT_SAVED_STATUS, SHIPMENT_EDITABLE_STATUS]
      )
    end

    it 'freezes ALL_SHIPMENT_STATUSES' do
      expect(ALL_SHIPMENT_STATUSES).to be_frozen
    end
  end
end
