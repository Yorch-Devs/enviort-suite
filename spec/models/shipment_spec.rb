require 'rails_helper'

RSpec.describe Shipment, type: :model do
  subject(:shipment) { create(:shipment) }

  describe 'associations' do
    it { is_expected.to belong_to(:trip) }
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:recipient).optional }
    it { is_expected.to belong_to(:customer).optional }
    it { is_expected.to have_many(:packages).dependent(:destroy) }
    it { is_expected.to have_many(:payments).dependent(:destroy) }
  end

  describe 'enums' do
    it { is_expected.to define_enum_for(:status).with_values(ALL_SHIPMENT_STATUSES) }
    it { is_expected.to define_enum_for(:recipient_delivery_type).with_values(ALL_RECIPIENT_DELIVERY_TYPES) }
  end

  describe 'scopes' do
    describe '#registered' do
      let(:user) { create(:user) }
      let(:trip) { create(:trip) }
      let(:customer) { create(:customer) }
      let!(:registered_shipment) { create(:shipment, trip:, user:, customer:, status: SHIPMENT_SAVED_STATUS, shipment_number: 1) }
      let!(:draft_shipment) { create(:shipment, trip:, user:, customer:, status: SHIPMENT_DRAFT_STATUS, shipment_number: nil) }

      it 'returns only shipments with a shipment_number' do
        expect(described_class.registered).to contain_exactly(registered_shipment)
      end
    end

    describe '#registered_per_day' do
      let(:date) { Date.new(2026, 9, 10) }
      let(:user) { create(:user) }
      let(:trip) { create(:trip) }
      let(:customer) { create(:customer) }
      let!(:shipment_on_date) { create(:shipment, trip:, user:, status: SHIPMENT_SAVED_STATUS, customer:, shipment_number: 1, registered_at: date.noon) }
      let!(:shipment_other_date) { create(:shipment, trip:, user:, status: SHIPMENT_SAVED_STATUS, customer:, shipment_number: 2, registered_at: (date + 1.day).noon) }
      let!(:unregistered_shipment) { create(:shipment, trip:, user:, status: SHIPMENT_DRAFT_STATUS, customer:, shipment_number: nil) }

      it 'returns only registered shipments within that day' do
        expect(described_class.registered_per_day(date)).to contain_exactly(shipment_on_date)
      end
    end
  end

  describe '#user_name' do
    it "returns the user's name" do
      expect(shipment.user_name).to eq(shipment.user.name)
    end
  end

  describe '#trip_readable' do
    it "returns the trip's readable date" do
      expect(shipment.trip_readable).to eq(shipment.trip.date_readable)
    end
  end

  describe '#registered_at_readable' do
    it 'returns the dashes date if registered_at is nil' do
      expect(shipment.registered_at_readable).to eq('--')
    end

    it 'returns the registered_at date formatted with the long I18n format' do
      shipment.update(shipment_number: 1, registered_at: Time.zone.today)
      expect(shipment.registered_at_readable).to eq(I18n.l(shipment.registered_at.to_time, format: :long))
    end
  end

  describe '#shipment_number_readable' do
    context 'when shipment_number is blank' do
      it 'returns --' do
        expect(shipment.shipment_number_readable).to eq('--')
      end
    end

    context 'when shipment_number is present' do
      subject(:shipment) { create(:shipment, shipment_number: 5) }

      it 'returns the shipment_number' do
        expect(shipment.shipment_number_readable).to eq(5)
      end
    end
  end

  describe '#status_readable' do
    {
      SHIPMENT_DRAFT_STATUS    => 'Borrador',
      SHIPMENT_SAVED_STATUS    => 'Guardado',
      SHIPMENT_EDITABLE_STATUS => 'Editando'
    }.each do |status, expected_text|
      it "returns '#{expected_text}' for #{status}" do
        shipment.status = status
        expect(shipment.status_readable).to eq(expected_text)
      end
    end
  end

  describe '#not_saved?' do
    it 'returns true when status is draft' do
      shipment.status = SHIPMENT_DRAFT_STATUS
      expect(shipment.not_saved?).to be_truthy
    end

    it 'returns false when status is saved' do
      shipment.status = SHIPMENT_SAVED_STATUS
      expect(shipment.not_saved?).to be_falsey
    end

    it 'returns true when status is editable' do
      shipment.status = SHIPMENT_EDITABLE_STATUS
      expect(shipment.not_saved?).to be_truthy
    end
  end

  describe '#ready_to_register?' do
    context 'when customer, recipient and packages are present and status is draft' do
      let!(:package) { create(:package, shipment:, price: 100) }

      it 'returns true' do
        expect(shipment.ready_to_register?).to be_truthy
      end
    end

    context 'when customer is missing' do
      before { shipment.customer = nil }

      it 'returns false' do
        expect(shipment.ready_to_register?).to be_falsey
      end
    end

    context 'when recipient is missing' do
      before { shipment.recipient = nil }

      it 'returns false' do
        expect(shipment.ready_to_register?).to be_falsey
      end
    end

    context 'when status is not draft' do
      subject(:shipment) { create(:shipment, status: SHIPMENT_SAVED_STATUS, shipment_number: 1) }

      it 'returns false' do
        expect(shipment.ready_to_register?).to be_falsey
      end
    end

    context 'when there are no packages' do
      it 'returns false' do
        expect(shipment.ready_to_register?).to be_falsey
      end
    end
  end

  describe '#total_sold' do
    let!(:package_one) { create(:package, shipment:, price: 100) }
    let!(:package_two) { create(:package, shipment:, price: 200) }

    it 'returns the sum of the packages prices' do
      expect(shipment.total_sold).to eq(300)
    end

    context 'when a package has insurance' do
      before { create(:package, shipment:, price: 50, insurance_cost: 20) }

      it 'includes the insurance cost' do
        expect(shipment.total_sold).to eq(370)
      end
    end
  end

  describe '#total_paid' do
    let!(:payment_one) { create(:payment, shipment:, amount: 100) }
    let!(:payment_two) { create(:payment, shipment:, amount: 50) }

    it 'returns the sum of the payments amounts' do
      expect(shipment.total_paid).to eq(150)
    end
  end

  describe '#remaining_balance' do
    let!(:package) { create(:package, shipment:, price: 300) }
    let!(:payment) { create(:payment, shipment:, amount: 100) }

    it 'returns the difference between total_sold and total_paid' do
      expect(shipment.remaining_balance).to eq(200)
    end
  end

  describe '#pending_for_payment?' do
    context 'when remaining_balance is positive' do
      let!(:package) { create(:package, shipment:, price: 300) }
      let!(:payment) { create(:payment, shipment:, amount: 100) }

      it 'returns true' do
        expect(shipment.pending_for_payment?).to be_truthy
      end
    end

    context 'when remaining_balance is zero' do
      let!(:package) { create(:package, shipment:, price: 100) }
      let!(:payment) { create(:payment, shipment:, amount: 100) }

      it 'returns false' do
        expect(shipment.pending_for_payment?).to be_falsey
      end
    end
  end

  describe '#total_paid_by_cash' do
    context 'when there are cash payments' do
      let!(:payment) { create(:payment, shipment:, amount: 100, payment_method: CASH_PAYMENT_METHOD) }

      it 'returns the total paid in cash' do
        expect(shipment.total_paid_by_cash).to eq(100)
      end
    end

    context 'when there are no cash payments' do
      it 'returns the default amount' do
        expect(shipment.total_paid_by_cash).to eq(Shipment::DEFAULT_PAYMENT_AMOUNT)
      end
    end
  end

  describe '#total_paid_by_zelle' do
    context 'when there are zelle payments' do
      let!(:payment) { create(:payment, shipment:, amount: 100, payment_method: ZELLE_PAYMENT_METHOD) }

      it 'returns the total paid via zelle' do
        expect(shipment.total_paid_by_zelle).to eq(100)
      end
    end

    context 'when there are no zelle payments' do
      it 'returns the default amount' do
        expect(shipment.total_paid_by_zelle).to eq(Shipment::DEFAULT_PAYMENT_AMOUNT)
      end
    end
  end

  describe '#total_paid_by_card' do
    context 'when there are card payments' do
      let!(:payment) { create(:payment, shipment:, amount: 100, payment_method: CARD_PAYMENT_METHOD) }

      it 'returns the total paid via card' do
        expect(shipment.total_paid_by_card).to eq(100)
      end
    end

    context 'when there are no card payments' do
      it 'returns the default amount' do
        expect(shipment.total_paid_by_card).to eq(Shipment::DEFAULT_PAYMENT_AMOUNT)
      end
    end
  end

  describe '#customer_full_number' do
    context 'when customer is present' do
      it 'returns the full phone number with phone_code' do
        expect(shipment.customer_full_number).to eq("+#{shipment.customer_phone_code} #{shipment.customer_phone}")
      end
    end

    context 'when customer is not present' do
      before { shipment.customer = nil }

      it 'returns nil' do
        expect(shipment.customer_full_number).to be_nil
      end
    end
  end

  describe '#recipient_address' do
    context 'when recipient_delivery_type is home' do
      subject(:shipment) { create(:shipment, recipient_delivery_type: RECIPIENTS_DELIVERY_TYPE_AS_HOME) }

      it 'returns the home address' do
        expected = "#{shipment.recipient_home_address} #{shipment.recipient_zip_code} #{shipment.recipient_city} San Luis Potosí"
        expect(shipment.recipient_address).to eq(expected)
      end
    end

    context 'when recipient_delivery_type is pick_up' do
      subject(:shipment) do
        create(
          :shipment,
          recipient_delivery_type: RECIPIENTS_DELIVERY_TYPE_AS_PICK_UP,
          recipient_pickup_location: 'Warehouse 1'
        )
      end

      it 'returns the pickup location address' do
        expected = "#{shipment.recipient_pickup_location} #{shipment.recipient_city} San Luis Potosí"
        expect(shipment.recipient_address).to eq(expected)
      end
    end
  end

  describe '#purge_qrcode (before_destroy)' do
    context 'when qrcode is attached' do
      before do
        shipment.qrcode.attach(
          io: File.open(Rails.root.join('spec/fixtures/files/sample.pdf')),
          filename: 'sample.pdf',
          content_type: 'application/pdf'
        )
      end

      it 'purges the qrcode when the shipment is destroyed' do
        blob = shipment.qrcode.blob
        shipment.destroy
        expect(ActiveStorage::Blob.exists?(blob.id)).to be_falsey
      end
    end

    context 'when qrcode is not attached' do
      it 'destroys the shipment without error' do
        expect { shipment.destroy }.not_to raise_error
      end
    end
  end
end
