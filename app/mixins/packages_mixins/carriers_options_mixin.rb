module PackagesMixins
  module CarriersOptionsMixin
    CASTORES_CARRIER      = 'CASTORES'.freeze
    DHL_CARRIER           = 'DHL'.freeze
    ESTAFETA_CARRIER      = 'ESTAFETA'.freeze
    FEDEX_CARRIER         = 'FEDEX'.freeze
    PAQUETEXPRESS_CARRIER = 'PAQUETEXPRESS'.freeze
    REDPACK_CARRIER       = 'REDPACK'.freeze
    OTHER_CARRIER         = 'OTRO'.freeze

    ALL_CARRIERS = [
      CASTORES_CARRIER,
      DHL_CARRIER,
      ESTAFETA_CARRIER,
      FEDEX_CARRIER,
      PAQUETEXPRESS_CARRIER,
      REDPACK_CARRIER,
      OTHER_CARRIER
    ].freeze
  end
end
