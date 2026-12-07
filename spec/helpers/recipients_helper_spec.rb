require 'rails_helper'

RSpec.describe RecipientsHelper, type: :helper do
  describe '#delivery_type_as_home' do
    it 'returns the home delivery type constant' do
      expect(helper.delivery_type_as_home).to eq(RECIPIENTS_DELIVERY_TYPE_AS_HOME)
    end
  end

  describe '#delivery_type_as_pick_up' do
    it 'returns the pick_up delivery type constant' do
      expect(helper.delivery_type_as_pick_up).to eq(RECIPIENTS_DELIVERY_TYPE_AS_PICK_UP)
    end
  end

  describe '#mexico_state_readable' do
    subject(:readable_state) { mexico_state_readable(state) }

    {
      'BAJA_CALIFORNIA' => 'Baja California',
      'BAJA_CALIFORNIA_SUR' => 'Baja California Sur',
      'CIUDAD_DE_MÉXICO' => 'CDMX',
      'ESTADO_DE_MÉXICO' => 'Estado de México',
      'MICHOACÁN' => 'Michoacán',
      'NUEVO_LEÓN' => 'Nuevo León',
      'QUERÉTARO' => 'Querétaro',
      'QUINTANA_ROO' => 'Quintana Roo',
      'SAN_LUIS_POTOSÍ' => 'San Luis Potosí',
      'YUCATÁN' => 'Yucatán'
    }.each do |state_value, expected|
      context "when state is #{state_value}" do
        let(:state) { state_value }

        it "returns #{expected}" do
          expect(readable_state).to eq(expected)
        end
      end
    end

    [
      'AGUASCALIENTES',
      'CAMPECHE',
      'CHIAPAS',
      'CHIHUAHUA',
      'COAHUILA',
      'COLIMA',
      'DURANGO',
      'GUANAJUATO',
      'GUERRERO',
      'HIDALGO',
      'JALISCO',
      'MORELOS',
      'NAYARIT',
      'OAXACA',
      'PUEBLA',
      'SINALOA',
      'SONORA',
      'TABASCO',
      'TAMAULIPAS',
      'TLAXCALA',
      'VERACRUZ',
      'ZACATECAS',
      'OTRO'
    ].each do |state_value|
      context "when state is #{state_value}" do
        let(:state) { state_value }

        it 'returns the humanized state' do
          expect(readable_state).to eq(state.humanize)
        end
      end
    end
  end
end
