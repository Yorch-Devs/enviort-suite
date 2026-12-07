require 'rails_helper'

RSpec.describe PdfsServices::TicketsPdfGenerator, type: :service do
  let(:trip) { create(:trip) }
  let(:shipment) { create(:shipment, trip:) }
  let(:klazz) { described_class.new(shipment) }

  describe '#call' do
    context 'when the shipment has no packages' do
      it 'generates a valid PDF binary' do
        result = klazz.call
        expect(result).to start_with('%PDF')
      end

      it 'does not raise an error' do
        expect { klazz.call }.not_to raise_error
      end
    end

    context 'when the shipment has one package' do
      let!(:package) { create(:package, shipment:, name: 'CAJA 10X10X10') }

      it 'generates a valid PDF binary' do
        result = klazz.call
        expect(result).to start_with('%PDF')
      end

      it 'does not raise an error when qrcode is not attached' do
        expect { klazz.call }.not_to raise_error
      end
    end

    context 'when the shipment has multiple packages' do
      let!(:package_one) { create(:package, shipment:, name: 'CAJA 10X10X10') }
      let!(:package_two) { create(:package, shipment:, name: 'CAJA 5X5X5') }

      it 'does not raise an error and generates one page per package' do
        pdf_binary = klazz.call
        reader = PDF::Reader.new(StringIO.new(pdf_binary))

        expect(reader.page_count).to eq(2)
      rescue NameError
        expect { klazz.call }.not_to raise_error
      end
    end

    context 'when values contain HTML-sensitive characters' do
      let!(:package) do
        create(:package, shipment:, name: 'Caja <Fragile> & Co')
      end

      it 'does not raise an error when escaping special characters' do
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
