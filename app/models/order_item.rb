class OrderItem < ApplicationRecord
  include MoneyRails::ActiveRecord::Monetizable

  belongs_to :order
  belongs_to :product_variant
  # The `belongs_to` association sets up a connection between this model and another,
  # indicating that each instance of this model refers to one instance of the associated model.
  # It adds methods to access and modify the associated object.
  # For example, `order_item.order` returns the associated Order instance.
  #
  # By default, Rails looks for a foreign key in this model's table,
  # like `order_id`, to link to the primary key of the associated table.
  # You can customize the association with options like `class_name` and `foreign_key`.
  # # Essentially, `belongs_to` sets up a foreign key relationship between this model and another.
  # This means that each instance of OrderItem stores a reference (foreign key) to a single instance of another model (like Order or ProductVariant).
  # This foreign key exists in this model's database table (e.g., `order_id` or `product_variant_id`),
  # and it ensures referential integrity by linking to the primary key of the associated record.
  # Through `belongs_to`, Rails provides methods to easily access and modify the related object,
  # while the foreign key keeps the underlying database consistent.
  monetize :price_cents
  monetize :total_cents

  validates :quantity, presence: true, numericality: { greater_than: 0 }
  validates :price_cents, presence: true

  before_save :calculate_total

  private

  def calculate_total
    self.total_cents = price_cents * quantity
    # We don't need to put `self.` on `price_cents` and `quantity` here because we are just reading their values.
    # In Ruby, you only need `self.` when calling a setter method (e.g., `self.price_cents =`),
    # to distinguish assignment from local variable initialization.
    # For reading an attribute, just using the name is enough and preferred.
  end
end
