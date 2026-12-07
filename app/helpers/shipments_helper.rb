module ShipmentsHelper
  include ShipmentsMixins::StatusesMixin
  include UserPermissionsMixins::PermissionsMixin

  def shipment_status_style(status)
    base_style = 'px-3 py-1 border rounded-full text-xs uppercase'

    case status
    when SHIPMENT_DRAFT_STATUS
      "#{base_style} text-gray-500 border-gray-400 bg-gray-50"
    when SHIPMENT_SAVED_STATUS
      "#{base_style} text-green-500 border-green-400 bg-green-50"
    when SHIPMENT_EDITABLE_STATUS
      "#{base_style} text-blue-500 border-blue-400 bg-blue-50"
    end
  end

  def shipment_back_path(shipment)
    current_trip = Trip.order(date: :desc).first
    return shipments_path if shipment.trip == current_trip || !current_user.can?(TRIPS_READ)

    trip_path(shipment.trip)
  end
end
