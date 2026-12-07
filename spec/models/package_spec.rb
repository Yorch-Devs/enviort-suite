require 'rails_helper'

RSpec.describe Package, type: :model do
  subject(:package) { create(:package) }

  describe 'associations' do
    it { is_expected.to belong_to(:shipment) }
    it { is_expected.to belong_to(:product).optional }
    it { is_expected.to belong_to(:package_insurance_plan).optional }
  end

  describe 'enums' do
    it { is_expected.to define_enum_for(:status).with_values(ALL_PACKAGES_STATUSES) }
  end

  describe '#shipment_number' do
    it "returns the shipment's shipment_number" do
      expect(package.shipment_number).to eq(package.shipment.shipment_number)
    end
  end

  describe '#readable_status' do
    {
      IN_PREPARATION_STATUS       => 'En preparación',
      READY_TO_SHIP_STATUS        => 'Listo para salir',
      IN_TRANSIT_STATUS           => 'En ruta',
      ARRIVED_IN_MEXICO_STATUS    => 'Llegó a Mexico',
      HANDED_TO_CARRIER_STATUS    => 'Viajando a su destino final',
      AVAILABLE_FOR_PICKUP_STATUS => 'Disponible para recoger',
      DELIVERED_STATUS            => 'Entregado',
      LOST_STATUS                 => 'Extraviado',
      SHIPMENT_RETURNED           => 'Regresado'
    }.each do |status, expected_text|
      it "returns '#{expected_text}' for #{status}" do
        package.status = status
        expect(package.readable_status).to eq(expected_text)
      end
    end
  end

  describe '#declaration_readable' do
    context 'when declaration is present' do
      it 'returns the declaration text' do
        package = build(:package, declaration: 'Caja rota en la esquina superior')
        expect(package.declaration_readable).to eq('Caja rota en la esquina superior')
      end
    end

    context 'when declaration is blank' do
      it 'returns "N/A" for nil declaration' do
        package = build(:package, declaration: nil)
        expect(package.declaration_readable).to eq('N/A')
      end

      it 'returns "N/A" for an empty string declaration' do
        package = build(:package, declaration: '')
        expect(package.declaration_readable).to eq('N/A')
      end
    end
  end

  describe '#public_notes_readable' do
    context 'when public_notes is present' do
      it 'returns the public_notes text' do
        package = build(:package, public_notes: 'Caja rota en la esquina superior')
        expect(package.public_notes_readable).to eq('Caja rota en la esquina superior')
      end
    end

    context 'when public_notes is blank' do
      it 'returns "N/A" for nil public_notes' do
        package = build(:package, public_notes: nil)
        expect(package.public_notes_readable).to eq('N/A')
      end

      it 'returns "N/A" for an empty string public_notes' do
        package = build(:package, public_notes: '')
        expect(package.public_notes_readable).to eq('N/A')
      end
    end
  end

  describe '#total_price' do
    it 'returns the price when there are no extra charges' do
      package = build(:package, price: 100)
      expect(package.total_price).to eq(100)
    end

    it 'adds the insurance cost to the price' do
      package = build(:package, price: 100, insurance_cost: 20)
      expect(package.total_price).to eq(120)
    end

    it 'adds the zone fee to the price' do
      package = build(:package, price: 100, zone_fee: 15)
      expect(package.total_price).to eq(115)
    end

    it 'adds the overweight fee to the price' do
      package = build(:package, price: 100, overweight_fee: 5)
      expect(package.total_price).to eq(105)
    end

    it 'adds all the charges together' do
      package = build(:package, price: 100, insurance_cost: 20, zone_fee: 15, overweight_fee: 5)
      expect(package.total_price).to eq(140)
    end

    it 'keeps the cents when the values have decimals' do
      package = build(:package, price: 99.99, insurance_cost: 20.5, zone_fee: 15.25, overweight_fee: 2.75)
      expect(package.total_price).to eq(BigDecimal('138.49'))
    end
  end
end
