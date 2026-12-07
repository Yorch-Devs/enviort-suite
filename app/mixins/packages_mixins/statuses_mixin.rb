module PackagesMixins
  module StatusesMixin
    IN_PREPARATION_STATUS       = 'in_preparation'.freeze
    READY_TO_SHIP_STATUS        = 'ready_to_ship'.freeze
    IN_TRANSIT_STATUS           = 'in_transit'.freeze
    ARRIVED_IN_MEXICO_STATUS    = 'arrived_in_mexico'.freeze
    HANDED_TO_CARRIER_STATUS    = 'handed_to_carrier'.freeze
    AVAILABLE_FOR_PICKUP_STATUS = 'available_for_pickup'.freeze
    DELIVERED_STATUS            = 'delivered'.freeze
    LOST_STATUS                 = 'lost'.freeze
    SHIPMENT_RETURNED           = 'returned'.freeze

    ALL_PACKAGES_STATUSES = [
      IN_PREPARATION_STATUS,
      READY_TO_SHIP_STATUS,
      IN_TRANSIT_STATUS,
      ARRIVED_IN_MEXICO_STATUS,
      HANDED_TO_CARRIER_STATUS,
      AVAILABLE_FOR_PICKUP_STATUS,
      DELIVERED_STATUS,
      LOST_STATUS,
      SHIPMENT_RETURNED,
    ].freeze
  end
end
