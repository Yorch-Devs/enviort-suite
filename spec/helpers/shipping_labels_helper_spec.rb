require 'rails_helper'

RSpec.describe ShippingLabelsHelper, type: :helper do
  describe '#available_carriers' do
    it 'returns all available carriers' do
      expect(helper.available_carriers).to eq(PackagesMixins::CarriersOptionsMixin::ALL_CARRIERS)
    end
  end
end
