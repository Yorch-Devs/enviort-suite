require 'rails_helper'

RSpec.describe PackagesServices::QrcodeGenerator, type: :service do
  let(:trip) { create(:trip) }
  let(:shipment) { create(:shipment, trip:) }
  let(:package) { create(:package, shipment:) }
  let(:klazz) { described_class.new(shipment.id, package.id) }

  describe '#call' do
    context 'when the package does not have a qrcode attached' do
      it 'attaches a qrcode to the package' do
        klazz.call
        expect(package.reload.qrcode).to be_attached
      end

      it 'attaches the file with the correct filename' do
        klazz.call
        expect(package.reload.qrcode.filename.to_s).to eq('qrcode.png')
      end

      it 'attaches the file with the correct content_type' do
        klazz.call
        expect(package.reload.qrcode.content_type).to eq('image/png')
      end

      it 'encodes the shipment and package public URL in the qrcode' do
        stub_const('ENV', ENV.to_hash.merge('APP_DOMAIN' => 'https://example.com'))

        expect(RQRCode::QRCode).to receive(:new)
          .with("https://example.com/public/shipments/#{shipment.id}/packages/#{package.id}")
          .and_call_original

        klazz.call
      end
    end

    context 'when the package already has a qrcode attached' do
      before do
        package.qrcode.attach(
          io: File.open(Rails.root.join('spec/fixtures/files/sample.pdf')),
          filename: 'existing_qrcode.png',
          content_type: 'image/png'
        )
      end

      it 'does not attach a new qrcode' do
        expect { klazz.call }.not_to(change { package.reload.qrcode.filename.to_s })
      end

      it 'does not generate a new QR code' do
        expect(RQRCode::QRCode).not_to receive(:new)
        klazz.call
      end
    end

    context 'when the shipment does not exist' do
      let(:klazz) { described_class.new('non-existent-id', package.id) }

      it 'raises RecordNotFound' do
        expect { klazz.call }.to raise_error(ActiveRecord::RecordNotFound)
      end
    end

    context 'when the package does not exist for that shipment' do
      let(:other_shipment) { create(:shipment, trip:) }
      let(:other_package) { create(:package, shipment: other_shipment) }
      let(:klazz) { described_class.new(shipment.id, other_package.id) }

      it 'raises RecordNotFound' do
        expect { klazz.call }.to raise_error(ActiveRecord::RecordNotFound)
      end
    end
  end
end
