require 'rails_helper'

RSpec.describe PackagesHelper, type: :helper do
  describe '#package_status_style' do
    {
      IN_PREPARATION_STATUS       => 'bg-gray-100',
      READY_TO_SHIP_STATUS        => 'bg-blue-100',
      IN_TRANSIT_STATUS           => 'bg-yellow-100',
      ARRIVED_IN_MEXICO_STATUS    => 'bg-indigo-100',
      HANDED_TO_CARRIER_STATUS    => 'bg-purple-100',
      AVAILABLE_FOR_PICKUP_STATUS => 'bg-cyan-100',
      DELIVERED_STATUS            => 'bg-green-100',
      LOST_STATUS                 => 'bg-red-100',
      SHIPMENT_RETURNED           => 'bg-orange-100'
    }.each do |status, expected_class|
      it "returns '#{expected_class}' for #{status}" do
        expect(helper.package_status_style(status)).to eq(expected_class)
      end
    end

    it 'returns nil for an unknown status' do
      expect(helper.package_status_style('not_a_real_status')).to be_nil
    end
  end

  describe '#package_all_statuses' do
    it 'returns all package statuses' do
      expect(helper.package_all_statuses).to eq(PackagesMixins::StatusesMixin::ALL_PACKAGES_STATUSES)
    end
  end

  describe '#humanize_package_status' do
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
        expect(helper.humanize_package_status(status)).to eq(expected_text)
      end
    end

    it 'returns nil for an unknown status' do
      expect(helper.humanize_package_status('not_a_real_status')).to be_nil
    end
  end

  describe '#package_select_status_color' do
    base_style = 'text-xs px-3 py-2 rounded-xl border'

    {
      IN_PREPARATION_STATUS       => "#{base_style} bg-gray-50 text-gray-500 border-gray-500",
      READY_TO_SHIP_STATUS        => "#{base_style} bg-lime-50 text-lime-500 border-lime-500",
      IN_TRANSIT_STATUS           => "#{base_style} bg-purple-50 text-purple-500 border-purple-500",
      ARRIVED_IN_MEXICO_STATUS    => "#{base_style} bg-sky-50 text-sky-500 border-sky-500",
      HANDED_TO_CARRIER_STATUS    => "#{base_style} bg-indigo-50 text-indigo-500 border-indigo-500",
      AVAILABLE_FOR_PICKUP_STATUS => "#{base_style} bg-blue-50 text-blue-500 border-blue-500",
      DELIVERED_STATUS            => "#{base_style} bg-green-50 text-green-500 border-green-500",
      LOST_STATUS                 => "#{base_style} bg-red-50 text-red-500 border-red-500",
      SHIPMENT_RETURNED           => "#{base_style} bg-yellow-50 text-yellow-500 border-yellow-500"
    }.each do |status, expected_class|
      it "returns the correct classes for #{status}" do
        expect(helper.package_select_status_color(status)).to eq(expected_class)
      end
    end

    it 'returns nil for an unknown status' do
      expect(helper.package_select_status_color('not_a_real_status')).to be_nil
    end
  end

  describe '#package_carrier_color' do
    {
      CASTORES_CARRIER      => 'bg-orange-50 text-orange-500',
      DHL_CARRIER           => 'bg-yellow-50 text-yellow-500',
      ESTAFETA_CARRIER      => 'bg-red-50 text-red-500',
      FEDEX_CARRIER         => 'bg-purple-50 text-purple-500',
      PAQUETEXPRESS_CARRIER => 'bg-green-50 text-green-500',
      REDPACK_CARRIER       => 'bg-blue-50 text-blue-500',
      OTHER_CARRIER         => 'bg-gray-50 text-gray-500'
    }.each do |carrier, expected_class|
      it "returns the correct classes for #{carrier}" do
        expect(helper.package_carrier_color(carrier)).to eq(expected_class)
      end
    end

    it 'returns nil for an unknown carrier' do
      expect(helper.package_carrier_color('NOT_A_REAL_CARRIER')).to be_nil
    end
  end
end
