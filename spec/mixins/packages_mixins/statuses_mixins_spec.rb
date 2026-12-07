require 'rails_helper'

RSpec.describe PackagesMixins::StatusesMixin do
  describe 'constants' do
    it 'includes all statuses in ALL_PACKAGES_STATUSES, in order' do
      expect(ALL_PACKAGES_STATUSES).to eq(
        [
          IN_PREPARATION_STATUS,
          READY_TO_SHIP_STATUS,
          IN_TRANSIT_STATUS,
          ARRIVED_IN_MEXICO_STATUS,
          HANDED_TO_CARRIER_STATUS,
          AVAILABLE_FOR_PICKUP_STATUS,
          DELIVERED_STATUS,
          LOST_STATUS,
          SHIPMENT_RETURNED
        ]
      )
    end

    it 'freezes ALL_PACKAGES_STATUSES' do
      expect(ALL_PACKAGES_STATUSES).to be_frozen
    end
  end
end
