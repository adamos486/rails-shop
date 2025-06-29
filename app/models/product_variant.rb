class ProductVariant < ApplicationRecord
  belongs_to :product
  has_many :order_items
  has_one :inventory_item

  validates :sku, presence: true, uniqueness: true
  validates :title, presence: true
  # Presence and uniqueness are validated using the 'validates' method
  # which specifies the attribute and the validation rules
  # Presence and uniqueness validations can also be applied to other attributes
  # For example, you might want to ensure a variant's `barcode` is present and unique
  # validates :barcode, presence: true, uniqueness: true

  # These validation helpers help maintain data integrity by ensuring required fields are not empty
  # and that they are unique within the database scope to avoid duplicates.

  delegate :name, to: :product, prefix: true
  # This delegate method allows instances of ProductVariant to call `product_name`
  # which forwards the call to the associated Product object’s `name` attribute.
  # The `prefix: true` option prefixes the delegated method with `product_`
  # to avoid method name collisions and make it clear that the name belongs to the product.
  # This is a convenient way to access related object's attributes directly from the model.
end
