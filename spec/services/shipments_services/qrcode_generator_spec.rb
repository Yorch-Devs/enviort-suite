require 'rails_helper'

RSpec.describe ShipmentsServices::QrcodeGenerator, type: :service do
  let(:trip) { create(:trip) }
  let(:shipment) { create(:shipment, trip:) }
  let(:klazz) { described_class.new(shipment.id) }

  describe '#call' do
    context 'when the shipment does not have a qrcode attached' do
      it 'attaches a qrcode to the shipment' do
        klazz.call
        expect(shipment.reload.qrcode).to be_attached
      end

      it 'attaches the file with the correct filename' do
        klazz.call
        expect(shipment.reload.qrcode.filename.to_s).to eq('qrcode.png')
      end

      it 'attaches the file with the correct content_type' do
        klazz.call
        expect(shipment.reload.qrcode.content_type).to eq('image/png')
      end

      it 'encodes the shipment public URL in the qrcode' do
        stub_const('ENV', ENV.to_hash.merge('APP_DOMAIN' => 'https://example.com'))

        expect(RQRCode::QRCode).to receive(:new)
          .with("https://example.com/public/shipments/#{shipment.id}")
          .and_call_original

        klazz.call
      end
    end

    context 'when the shipment already has a qrcode attached' do
      before do
        shipment.qrcode.attach(
          io: File.open(Rails.root.join('spec/fixtures/files/sample.pdf')),
          filename: 'existing_qrcode.png',
          content_type: 'image/png'
        )
      end

      it 'does not attach a new qrcode' do
        expect { klazz.call }.not_to(change { shipment.reload.qrcode.filename.to_s })
      end

      it 'does not generate a new QR code' do
        expect(RQRCode::QRCode).not_to receive(:new)
        klazz.call
      end
    end

    context 'when the shipment does not exist' do
      let(:klazz) { described_class.new('non-existent-id') }

      it 'raises RecordNotFound' do
        expect { klazz.call }.to raise_error(ActiveRecord::RecordNotFound)
      end
    end
  end
end
