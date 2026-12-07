module PackagesHelper
  include PackagesMixins::StatusesMixin
  include PackagesMixins::CarriersOptionsMixin

  def package_status_style(status)
    case status
    when IN_PREPARATION_STATUS then 'bg-gray-100'
    when READY_TO_SHIP_STATUS then 'bg-blue-100'
    when IN_TRANSIT_STATUS then 'bg-yellow-100'
    when ARRIVED_IN_MEXICO_STATUS then 'bg-indigo-100'
    when HANDED_TO_CARRIER_STATUS then 'bg-purple-100'
    when AVAILABLE_FOR_PICKUP_STATUS then 'bg-cyan-100'
    when DELIVERED_STATUS then 'bg-green-100'
    when LOST_STATUS then 'bg-red-100'
    when SHIPMENT_RETURNED then 'bg-orange-100'
    end
  end

  def package_all_statuses
    PackagesMixins::StatusesMixin::ALL_PACKAGES_STATUSES
  end

  def humanize_package_status(status)
    case status
    when IN_PREPARATION_STATUS then 'En preparación'
    when READY_TO_SHIP_STATUS then 'Listo para salir'
    when IN_TRANSIT_STATUS then 'En ruta'
    when ARRIVED_IN_MEXICO_STATUS then 'Llegó a Mexico'
    when HANDED_TO_CARRIER_STATUS then 'Viajando a su destino final'
    when AVAILABLE_FOR_PICKUP_STATUS then 'Disponible para recoger'
    when DELIVERED_STATUS then 'Entregado'
    when LOST_STATUS then 'Extraviado'
    when SHIPMENT_RETURNED then 'Regresado'
    end
  end

  def package_select_status_color(status)
    base_style = 'text-xs px-3 py-2 rounded-xl border'
    case status
    when IN_PREPARATION_STATUS
      "#{base_style} bg-gray-50 text-gray-500 border-gray-500"
    when READY_TO_SHIP_STATUS
      "#{base_style} bg-lime-50 text-lime-500 border-lime-500"
    when IN_TRANSIT_STATUS
      "#{base_style} bg-purple-50 text-purple-500 border-purple-500"
    when ARRIVED_IN_MEXICO_STATUS
      "#{base_style} bg-sky-50 text-sky-500 border-sky-500"
    when HANDED_TO_CARRIER_STATUS
      "#{base_style} bg-indigo-50 text-indigo-500 border-indigo-500"
    when AVAILABLE_FOR_PICKUP_STATUS
      "#{base_style} bg-blue-50 text-blue-500 border-blue-500"
    when DELIVERED_STATUS
      "#{base_style} bg-green-50 text-green-500 border-green-500"
    when LOST_STATUS
      "#{base_style} bg-red-50 text-red-500 border-red-500"
    when SHIPMENT_RETURNED
      "#{base_style} bg-yellow-50 text-yellow-500 border-yellow-500"
    end
  end

  def package_carrier_color(carrier)
    case carrier
    when CASTORES_CARRIER
      'bg-orange-50 text-orange-500'
    when DHL_CARRIER
      'bg-yellow-50 text-yellow-500'
    when ESTAFETA_CARRIER
      'bg-red-50 text-red-500'
    when FEDEX_CARRIER
      'bg-purple-50 text-purple-500'
    when PAQUETEXPRESS_CARRIER
      'bg-green-50 text-green-500'
    when REDPACK_CARRIER
      'bg-blue-50 text-blue-500'
    when OTHER_CARRIER
      'bg-gray-50 text-gray-500'
    end
  end
end
