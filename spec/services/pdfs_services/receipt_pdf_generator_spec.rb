require 'rails_helper'

RSpec.describe PdfsServices::ReceiptPdfGenerator, type: :service do
  let(:trip) { create(:trip) }
  let(:shipment) { create(:shipment, trip:) }
  let!(:package) { create(:package, shipment:, name: 'CAJA 10X10X10', price: 500) }

  let(:data) do
    {
      shipment_number: shipment.shipment_number,
      trip_readable: shipment.trip_readable,
      customer_name: shipment.customer_name,
      recipient_name: shipment.recipient_name,
      recipient_address: shipment.recipient_address,
      qrcode: shipment.qrcode,
      packages: [package],
      total_spent: 500
    }
  end

  let(:klazz) { described_class.new(data) }

  describe '#call' do
    it 'generates a valid PDF binary' do
      result = klazz.call
      expect(result).to start_with('%PDF')
    end

    it 'does not raise an error when qrcode is not attached' do
      expect { klazz.call }.not_to raise_error
    end

    context 'when there are multiple packages' do
      let!(:package_two) { create(:package, shipment:, name: 'CAJA 5X5X5', price: 100) }
      let(:data) do
        {
          shipment_number: shipment.shipment_number,
          trip_readable: shipment.trip_readable,
          customer_name: shipment.customer_name,
          recipient_name: shipment.recipient_name,
          recipient_address: shipment.recipient_address,
          qrcode: shipment.qrcode,
          packages: [package, package_two],
          total_spent: 600
        }
      end

      it 'does not raise an error' do
        expect { klazz.call }.not_to raise_error
      end
    end

    context 'when values contain HTML-sensitive characters' do
      let!(:package_with_special_chars) do
        create(:package, shipment:, name: 'Caja <Fragile> & Co', price: 75)
      end
      let(:data) do
        {
          shipment_number: shipment.shipment_number,
          trip_readable: shipment.trip_readable,
          customer_name: '<script>alert(1)</script>',
          recipient_name: shipment.recipient_name,
          recipient_address: shipment.recipient_address,
          qrcode: shipment.qrcode,
          packages: [package_with_special_chars],
          total_spent: 75
        }
      end

      it 'does not raise an error when escaping special characters' do
        expect { klazz.call }.not_to raise_error
      end
    end

    context 'when a package has insurance' do
      before { package.update!(insurance_cost: 20, insurance_coverage: 100) }

      it 'does not raise an error' do
        expect { klazz.call }.not_to raise_error
      end
    end
  end

  describe '#esc' do
    it 'escapes ampersands' do
      expect(klazz.send(:esc, 'Fish & Chips')).to eq('Fish &amp; Chips')
    end

    it 'escapes less-than signs' do
      expect(klazz.send(:esc, '5 < 10')).to eq('5 &lt; 10')
    end

    it 'escapes greater-than signs' do
      expect(klazz.send(:esc, '10 > 5')).to eq('10 &gt; 5')
    end

    it 'escapes multiple special characters together' do
      expect(klazz.send(:esc, '<b>A & B > C</b>')).to eq('&lt;b&gt;A &amp; B &gt; C&lt;/b&gt;')
    end

    it 'converts non-string values to string before escaping' do
      expect(klazz.send(:esc, 123)).to eq('123')
    end

    it 'handles nil by returning an empty string' do
      expect(klazz.send(:esc, nil)).to eq('')
    end
  end
end
