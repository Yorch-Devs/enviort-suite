require 'rails_helper'

RSpec.describe PackagesJobs::QrcodeGeneratorJob, type: :job do
  let(:trip) { create(:trip) }
  let(:shipment) { create(:shipment, trip:) }
  let(:package) { create(:package, shipment:) }

  describe '#perform' do
    it 'calls PackagesServices::QrcodeGenerator with the shipment_id and package_id' do
      service = instance_double(PackagesServices::QrcodeGenerator, call: true)
      allow(PackagesServices::QrcodeGenerator).to receive(:new).with(shipment.id, package.id).and_return(service)

      described_class.perform_now(shipment.id, package.id)

      expect(service).to have_received(:call)
    end

    it 'attaches a qrcode to the package when performed' do
      described_class.perform_now(shipment.id, package.id)
      expect(package.reload.qrcode).to be_attached
    end
  end

  describe 'queue' do
    it 'is enqueued on the default queue' do
      expect(described_class.new.queue_name).to eq('default')
    end
  end
end
