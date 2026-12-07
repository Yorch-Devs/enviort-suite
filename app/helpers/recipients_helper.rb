module RecipientsHelper
  include RecipientsMixins::StatesMixin
  include RecipientsMixins::DeliveryTypesMixin

  def delivery_type_as_home
    RECIPIENTS_DELIVERY_TYPE_AS_HOME
  end

  def delivery_type_as_pick_up
    RECIPIENTS_DELIVERY_TYPE_AS_PICK_UP
  end
end
