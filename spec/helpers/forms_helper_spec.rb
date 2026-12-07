require 'rails_helper'

RSpec.describe FormsHelper, type: :helper do
  describe '#error_border' do
    it 'returns the error border classes when has_error is true' do
      expect(helper.error_border(true)).to eq('border border-red-500')
    end

    it 'returns nil when has_error is false' do
      expect(helper.error_border(false)).to be_nil
    end

    it 'returns nil when has_error is nil' do
      expect(helper.error_border(nil)).to be_nil
    end

    it 'returns the error border classes when has_error is a truthy value' do
      expect(helper.error_border('some error')).to eq('border border-red-500')
    end
  end
end
