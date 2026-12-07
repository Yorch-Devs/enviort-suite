class Package < ApplicationRecord
  include PackagesMixins::StatusesMixin

  belongs_to :shipment
  belongs_to :product, optional: true
  belongs_to :package_insurance_plan, optional: true

  has_one_attached :qrcode
  has_one_attached :shipping_label

  before_destroy :purge_shipping_label
  before_destroy :purge_qrcode

  enum status: ALL_PACKAGES_STATUSES

  def shipment_number
    shipment.shipment_number
  end

  def public_notes_readable
    public_notes.blank? ? 'N/A' : public_notes
  end

  def declaration_readable
    declaration.blank? ? 'N/A' : declaration
  end

  def readable_status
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

  def total_price
    price + insurance_cost + zone_fee + overweight_fee
  end

  private

  def purge_shipping_label
    shipping_label.purge if shipping_label.attached?
  end

  def purge_qrcode
    qrcode.purge if qrcode.attached?
  end
end
