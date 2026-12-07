module RecipientsMixins
  module DeliveryTypesMixin
    RECIPIENTS_DELIVERY_TYPE_AS_HOME    = 'home'.freeze
    RECIPIENTS_DELIVERY_TYPE_AS_PICK_UP = 'pick_up'.freeze

    ALL_RECIPIENT_DELIVERY_TYPES = [
      RECIPIENTS_DELIVERY_TYPE_AS_HOME,
      RECIPIENTS_DELIVERY_TYPE_AS_PICK_UP
    ].freeze
  end
end
