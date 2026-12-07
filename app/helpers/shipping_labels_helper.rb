module ShippingLabelsHelper
  include PackagesMixins::CarriersOptionsMixin

  def available_carriers
    ALL_CARRIERS
  end
end
