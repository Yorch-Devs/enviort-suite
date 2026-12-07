require 'rails_helper'

RSpec.describe ShipmentsForms::ConfirmShipment, type: :form do
  include ActiveSupport::Testing::TimeHelpers

  let(:trip) { create(:trip) }
  let(:shipment) { create(:shipment, trip:, status: SHIPMENT_DRAFT_STATUS) }
  let(:options) { { shipment:, trip: } }
  let(:klazz) { described_class.new(options) }

  before do
    allow(shipment).to receive(:ready_to_register?).and_return(true)
  end

  def create_registered_shipment(number:, registered_at:, on_trip: trip)
    create(
      :shipment,
      trip: on_trip,
      status: SHIPMENT_SAVED_STATUS,
      shipment_number: number,
      registered_at:,
      user: shipment.user,
      customer: shipment.customer
    )
  end

  describe 'attributes' do
    it { is_expected.to respond_to(:shipment) }
    it { is_expected.to respond_to(:trip) }
  end

  describe 'validations' do
    it 'validates presence of shipment' do
      klazz.shipment = nil
      expect(klazz.valid?).to be_falsey
    end

    it 'validates presence of trip' do
      klazz.trip = nil
      expect(klazz.valid?).to be_falsey
    end

    context 'when shipment is not draft' do
      let(:shipment) { create(:shipment, trip:, status: SHIPMENT_SAVED_STATUS) }

      it 'is invalid' do
        expect(klazz.valid?).to be_falsey
      end

      it 'adds not_draft error' do
        klazz.valid?
        expect(klazz.errors[:shipment]).to include('no está como borrador')
      end
    end
  end

  describe '#save' do
    it 'returns false if invalid' do
      klazz.trip = nil
      expect(klazz.save).to be_falsey
    end

    context 'when shipment is not ready to register' do
      before do
        allow(shipment).to receive(:ready_to_register?).and_return(false)
      end

      it 'returns false' do
        expect(klazz.save).to be_falsey
      end

      it 'does not save the shipment' do
        expect { klazz.save }.not_to(change { shipment.reload.status })
      end
    end

    context 'when valid and ready to register' do
      it 'returns true' do
        expect(klazz.save).to be_truthy
      end

      it 'does not create a new shipment record' do
        expect { klazz.save }.not_to change(Shipment, :count)
      end

      it 'sets the shipment status to saved' do
        expect { klazz.save }.to change { shipment.reload.status }.to(SHIPMENT_SAVED_STATUS)
      end

      it 'sets the registered_at timestamp' do
        expect { klazz.save }.to change { shipment.reload.registered_at }.from(nil)
        expect(shipment.reload.registered_at).to be_present
      end

      describe 'monthly shipment number' do
        let(:now) { Time.zone.local(2026, 11, 15, 12, 0) }

        around { |example| travel_to(now) { example.run } }

        context 'when there is no registered shipment in the current month' do
          it 'sets the shipment_number to the default number' do
            klazz.save
            expect(shipment.reload.shipment_number).to eq(described_class::DEFAULT_SHIPMENT_NUMBER)
          end
        end

        context 'when there is a registered shipment in the current month for the same trip' do
          before { create_registered_shipment(number: 5, registered_at: now - 2.days) }

          it 'sets the shipment_number as the next consecutive number' do
            klazz.save
            expect(shipment.reload.shipment_number).to eq(6)
          end
        end

        context 'when the last shipment of the month belongs to another trip' do
          let(:other_trip) { create(:trip, date: trip.date - 15.days) }

          before { create_registered_shipment(number: 100, registered_at: now - 10.days, on_trip: other_trip) }

          it 'continues the numbering of the month' do
            klazz.save
            expect(shipment.reload.shipment_number).to eq(101)
          end
        end

        context 'when the only registered shipments are from the previous month' do
          before { create_registered_shipment(number: 250, registered_at: now - 1.month) }

          it 'restarts the numbering at the default number' do
            klazz.save
            expect(shipment.reload.shipment_number).to eq(described_class::DEFAULT_SHIPMENT_NUMBER)
          end
        end

        context 'when there are shipments from the previous month and the current month' do
          before do
            create_registered_shipment(number: 250, registered_at: now - 1.month)
            create_registered_shipment(number: 3, registered_at: now - 1.day)
          end

          it 'continues from the current month only' do
            klazz.save
            expect(shipment.reload.shipment_number).to eq(4)
          end
        end

        context 'when registering on the last day of the month' do
          let(:now) { Time.zone.local(2026, 11, 30, 23, 30) }

          before { create_registered_shipment(number: 7, registered_at: Time.zone.local(2026, 11, 30, 10, 0)) }

          it 'includes the shipments registered earlier that day' do
            klazz.save
            expect(shipment.reload.shipment_number).to eq(8)
          end
        end
      end

      context 'when there are packages' do
        let!(:package) { create(:package, shipment:) }

        it 'updates the packages status to ready to ship' do
          expect { klazz.save }.to change { package.reload.status }.to('ready_to_ship')
        end
      end
    end
  end
end
