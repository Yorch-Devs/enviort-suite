module ShipmentsMixins
  module StatusesMixin
    SHIPMENT_DRAFT_STATUS    = 'draft'.freeze
    SHIPMENT_SAVED_STATUS    = 'saved'.freeze
    SHIPMENT_EDITABLE_STATUS = 'editable'.freeze

    ALL_SHIPMENT_STATUSES = [
      SHIPMENT_DRAFT_STATUS,
      SHIPMENT_SAVED_STATUS,
      SHIPMENT_EDITABLE_STATUS
    ].freeze
  end
end
