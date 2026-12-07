require 'rails_helper'

RSpec.describe ShipmentsQueries::LoadShowData, type: :query do
  let(:trip) { create(:trip) }
  let(:shipment) { create(:shipment, trip:) }
  let(:klazz) { described_class.new(shipment:) }

  describe '#call' do
    describe 'packages' do
      let!(:package_one) { create(:package, shipment:, created_at: 2.days.ago) }
      let!(:package_two) { create(:package, shipment:, created_at: 1.day.ago) }

      it 'returns the packages ordered by created_at descending' do
        expect(klazz.call[:packages]).to eq([package_two, package_one])
      end
    end

    describe 'payments' do
      let!(:payment_one) { create(:payment, shipment:, created_at: 2.days.ago) }
      let!(:payment_two) { create(:payment, shipment:, created_at: 1.day.ago) }

      it 'returns the payments ordered by created_at descending' do
        expect(klazz.call[:payments]).to eq([payment_two, payment_one])
      end
    end

    describe 'forms' do
      it 'returns an add_customer_form initialized with the shipment' do
        form = klazz.call[:add_customer_form]
        expect(form).to be_a(ShipmentsForms::AddCustomer)
        expect(form.shipment).to eq(shipment)
      end

      it 'returns an add_recipient_form initialized with the shipment' do
        form = klazz.call[:add_recipient_form]
        expect(form).to be_a(ShipmentsForms::AddRecipient)
        expect(form.shipment).to eq(shipment)
      end

      it 'returns a search_customer_form' do
        expect(klazz.call[:search_customer_form]).to be_a(ShipmentsForms::SearchCustomer)
      end

      it 'returns a search_recipient_form' do
        expect(klazz.call[:search_recipient_form]).to be_a(ShipmentsForms::SearchRecipient)
      end

      it 'returns a create_package_form initialized with the shipment' do
        form = klazz.call[:create_package_form]
        expect(form).to be_a(PackagesForms::CreatePackage)
        expect(form.shipment).to eq(shipment)
      end

      it 'returns a create_payment_form initialized with the shipment' do
        form = klazz.call[:create_payment_form]
        expect(form).to be_a(PaymentsForms::CreatePayment)
        expect(form.shipment).to eq(shipment)
      end
    end
  end
end
