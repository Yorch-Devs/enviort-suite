module ShippingLabelsForms
  class AttachShippingLabel < BaseForm
    include PackagesMixins::CarriersOptionsMixin

    MAXIMUM_FILE_SIZE             = 25.megabytes
    FILE_PDF_CONTENT_TYPE         = 'application/pdf'.freeze
    ALL_VALID_FILE_CONTENT_TYPES  = [FILE_PDF_CONTENT_TYPE].freeze

    attribute :carrier,         :string
    attribute :tracking_number, :string
    attribute :file
    attribute :package
    attribute :trip

    validates :tracking_number, :package, :trip, presence: true
    validate :carriers_allowed?, if: -> { carrier.present? }
    validate :file_content_type, if: -> { file.present? }
    validate :file_size, if: -> { file.present? }

    def save
      valid? ? perform : false
    end

    private

    def perform
      ActiveRecord::Base.transaction do
        package.carrier         = carrier.to_s
        package.tracking_number = tracking_number
        package.save!
        package.shipping_label.attach(file) if file.present?
      end

      true
    end

    def carriers_allowed?
      return if ALL_CARRIERS.include?(carrier)

      errors.add(:carrier, :carrier_invalid)
    end

    def file_content_type
      return if ALL_VALID_FILE_CONTENT_TYPES.include?(file.content_type)

      errors.add(:file, :invalid_file_content_type)
    end

    def file_size
      return if file.size < MAXIMUM_FILE_SIZE

      errors.add(:file, :size_invalid)
    end
  end
end
