require 'rails_helper'

RSpec.describe ApplicationHelper, type: :helper do
  describe '#format_amount' do
    it 'formats the value with a space delimiter' do
      expect(helper.format_amount(1000)).to eq('1 000')
    end

    it 'formats larger values correctly' do
      expect(helper.format_amount(1_000_000)).to eq('1 000 000')
    end

    it 'returns 0 when value is nil' do
      expect(helper.format_amount(nil)).to eq('0')
    end

    it 'returns 0 when value is false' do
      expect(helper.format_amount(false)).to eq('0')
    end
  end

  describe '#sidebar_link' do
    let(:path) { '/shipments' }

    context 'when it is the current page' do
      before { allow(helper).to receive(:current_page?).with(path).and_return(true) }

      it 'returns the active styles' do
        expect(helper.sidebar_link(path)).to include('bg-blue-800', 'text-white')
      end
    end

    context 'when it is not the current page' do
      before { allow(helper).to receive(:current_page?).with(path).and_return(false) }

      it 'returns the inactive styles' do
        expect(helper.sidebar_link(path)).to include('text-gray-200', 'hover:bg-blue-800')
      end
    end
  end

  describe '#menu_mobile_link' do
    let(:path) { '/shipments' }

    context 'when it is the current page' do
      before { allow(helper).to receive(:current_page?).with(path).and_return(true) }

      it 'returns the active styles' do
        expect(helper.menu_mobile_link(path)).to include('bg-blue-100', 'text-blue-700')
      end
    end

    context 'when it is not the current page' do
      before { allow(helper).to receive(:current_page?).with(path).and_return(false) }

      it 'returns the inactive styles' do
        expect(helper.menu_mobile_link(path)).to include('text-blue-700')
      end

      it 'does not include the active styles' do
        expect(helper.menu_mobile_link(path)).not_to include('bg-indigo-100')
      end
    end
  end

  describe '#currency_readable' do
    it 'formats the value as currency' do
      expect(helper.currency_readable(100)).to eq('$100.00 USD')
    end

    it 'formats decimal values correctly' do
      expect(helper.currency_readable(99.5)).to eq('$99.50 USD')
    end
  end

  describe '#date_readable' do
    let(:date) { Date.new(2026, 9, 10) }

    it 'formats the date using the long I18n format' do
      expect(helper.date_readable(date)).to eq(I18n.l(date.to_time, format: :long))
    end
  end
end
