module RecipientsMixins
  module StatesMixin
    MEXICO_STATES = [
      'AGUASCALIENTES',
      'BAJA_CALIFORNIA',
      'BAJA_CALIFORNIA_SUR',
      'CAMPECHE',
      'CHIAPAS',
      'CHIHUAHUA',
      'CIUDAD_DE_MÉXICO',
      'COAHUILA',
      'COLIMA',
      'DURANGO',
      'GUANAJUATO',
      'GUERRERO',
      'HIDALGO',
      'JALISCO',
      'ESTADO_DE_MÉXICO',
      'MICHOACÁN',
      'MORELOS',
      'NAYARIT',
      'NUEVO_LEÓN',
      'OAXACA',
      'PUEBLA',
      'QUERÉTARO',
      'QUINTANA_ROO',
      'SAN_LUIS_POTOSÍ',
      'SINALOA',
      'SONORA',
      'TABASCO',
      'TAMAULIPAS',
      'TLAXCALA',
      'VERACRUZ',
      'YUCATÁN',
      'ZACATECAS',
      'OTRO',
    ].freeze

    def mexico_state_readable(state)
      return if state.blank?

      case state
      when 'BAJA_CALIFORNIA' then 'Baja California'
      when 'BAJA_CALIFORNIA_SUR' then 'Baja California Sur'
      when 'CIUDAD_DE_MÉXICO' then 'CDMX'
      when 'ESTADO_DE_MÉXICO' then 'Estado de México'
      when 'MICHOACÁN' then 'Michoacán'
      when 'NUEVO_LEÓN' then 'Nuevo León'
      when 'QUERÉTARO' then 'Querétaro'
      when 'QUINTANA_ROO' then 'Quintana Roo'
      when 'SAN_LUIS_POTOSÍ' then 'San Luis Potosí'
      when 'YUCATÁN' then 'Yucatán'
      else state.humanize
      end
    end
  end
end
