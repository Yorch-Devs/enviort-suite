module ShipmentsForms
  class ConfirmShipment < BaseForm
    include ShipmentsMixins::StatusesMixin
    include PackagesMixins::StatusesMixin

    DEFAULT_SHIPMENT_NUMBER = 1

    attribute :shipment
    attribute :trip

    validates :shipment, :trip, presence: true
    validate :shipment_draft?, if: -> { shipment.present? }

    def save
      valid? && shipment.ready_to_register? ? perform : false
    end

    private

    def perform
      ActiveRecord::Base.transaction do
        shipment.shipment_number  = DEFAULT_SHIPMENT_NUMBER
        shipment.shipment_number  = DEFAULT_SHIPMENT_NUMBER + last_shipment_number if last_shipment_registered
        shipment.status           = SHIPMENT_SAVED_STATUS
        shipment.registered_at    = Time.zone.now
        shipment.save!
        shipment.packages.update_all(status: READY_TO_SHIP_STATUS)
      end
    end

    def last_shipment_registered
      @last_shipment_registered ||= Shipment
                                    .where(registered_at: Time.zone.now.all_month)
                                    .order(shipment_number: :desc)
                                    .first
    end

    def last_shipment_number
      last_shipment_registered.shipment_number
    end

    def shipment_draft?
      return if shipment.draft?

      errors.add(:shipment, :not_draft)
    end
  end
end
