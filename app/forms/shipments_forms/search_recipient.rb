module ShipmentsForms
  class SearchRecipient < BaseForm
    attribute :name,      :string
    attribute :phone,     :string
    attribute :zip_code,  :string

    validates :name, length: { maximum: 25 }, if: -> { name.present? }
    validates :phone, length: { maximum: 10 }, if: -> { phone.present? }
    validates :phone, numericality: { only_integer: true, message: 'debe tener solo números' }, if: -> { phone.present? }
  end
end
