require 'rails_helper'

RSpec.describe ShippingLabelsForms::AttachShippingLabel, type: :form do
  let(:package) { create(:package) }
  let(:shipment) { package.shipment }
  let(:trip) { shipment.trip }
  let(:carrier) { 'FEDEX' }
  let(:tracking_number) { '123456789' }
  let(:file) { fixture_file_upload('sample.pdf', 'application/pdf') }
  let(:options) { { trip:, package:, carrier:, tracking_number:, file: } }
  let(:klazz) { described_class.new(options) }

  describe 'attributes' do
    it { is_expected.to respond_to(:carrier) }
    it { is_expected.to respond_to(:tracking_number) }
    it { is_expected.to respond_to(:file) }
    it { is_expected.to respond_to(:package) }
    it { is_expected.to respond_to(:trip) }
  end

  describe 'validations' do
    it 'validates presence of tracking_number' do
      klazz.tracking_number = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates presence of package' do
      klazz.package = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates presence of trip' do
      klazz.trip = nil
      expect(klazz.valid?).to be_falsey
    end

    context 'when carrier is not allowed' do
      let(:carrier) { 'NOT_A_REAL_CARRIER' }

      it 'is invalid' do
        expect(klazz.valid?).to be_falsey
      end

      it 'adds carrier_invalid error' do
        klazz.valid?
        expect(klazz.errors[:carrier]).to include('no es valido')
      end
    end

    context 'when carrier is given in lowercase' do
      let(:carrier) { 'fedex' }

      it 'is invalid, since it does not match ALL_CARRIERS case-sensitively' do
        expect(klazz.valid?).to be_falsey
      end
    end

    context 'when carrier is blank' do
      let(:carrier) { nil }

      it 'is valid' do
        expect(klazz.valid?).to be_truthy
      end
    end

    context 'when file content type is not pdf' do
      let(:file) { fixture_file_upload('sample.pdf', 'image/png') }

      it 'is invalid' do
        expect(klazz.valid?).to be_falsey
      end

      it 'adds invalid_file_content_type error' do
        klazz.valid?
        expect(klazz.errors[:file]).to include('es un formato invalido')
      end
    end

    context 'when file exceeds the maximum size' do
      before do
        allow(file).to receive(:size).and_return(described_class::MAXIMUM_FILE_SIZE + 1)
      end

      it 'is invalid' do
        expect(klazz.valid?).to be_falsey
      end

      it 'adds size_invalid error' do
        klazz.valid?
        expect(klazz.errors[:file]).to include('es demasiado grande')
      end
    end

    context 'when file is blank' do
      let(:file) { nil }

      it 'is valid' do
        expect(klazz.valid?).to be_truthy
      end
    end
  end

  describe '#save' do
    it 'returns false if invalid' do
      klazz.tracking_number = nil
      expect(klazz.save).to be_falsey
    end

    it 'returns true if valid' do
      expect(klazz.save).to be_truthy
    end

    it 'does not create a new package record' do
      package.reload
      expect { klazz.save }.not_to change(Package, :count)
    end

    it 'sets the tracking_number of the package' do
      expect { klazz.save }.to change { package.reload.tracking_number }.to(tracking_number)
    end

    it 'sets the carrier of the package' do
      expect { klazz.save }.to change { package.reload.carrier }.to(carrier)
    end

    it 'attaches the shipping label file to the package' do
      klazz.save
      expect(package.reload.shipping_label).to be_attached
    end

    context 'when carrier is not given' do
      let(:carrier) { nil }

      it 'sets the carrier to an empty string' do
        expect { klazz.save }.to change { package.reload.carrier }.to('')
      end
    end

    context 'when file is not given' do
      let(:file) { nil }

      it 'does not attach any shipping label' do
        klazz.save
        expect(package.reload.shipping_label).not_to be_attached
      end

      it 'still updates the tracking_number' do
        expect { klazz.save }.to change { package.reload.tracking_number }.to(tracking_number)
      end
    end
  end
end
