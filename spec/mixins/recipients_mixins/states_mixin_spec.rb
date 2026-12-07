require 'rails_helper'

RSpec.describe RecipientsMixins::StatesMixin do
  let(:dummy_class) { Class.new { include RecipientsMixins::StatesMixin } }
  let(:instance) { dummy_class.new }

  describe 'MEXICO_STATES' do
    it 'includes 33 states' do
      expect(MEXICO_STATES.size).to eq(33)
    end

    it 'is frozen' do
      expect(MEXICO_STATES).to be_frozen
    end
  end
end
