class Order < ApplicationRecord
  # This class represents an order placed by a customer.
  # It includes associations with products and product variants,
  # as well as validations for required fields and uniqueness.
  includes MoneyRails::ActiveRecord::Monetizable

  belongs_to :customer
  has_many :order_items, dependent: :destroy
  # The `has_many :order_items` association uses the plural form because
  # it represents a collection of multiple `OrderItem` objects.
  # Rails convention is to use the plural form for `has_many` associations to
  # indicate multiple records.
  # The model itself is singular (`order_item.rb`) because each file and class
  # represents a single instance of that model.
  # So `OrderItem` is the name of the model, while `order_items` is the name
  # of the collection of those models in an association.
  has_many :product_variants, through: :order_items

  monetize :subtotal_cents
  monetize :tax_cents
  monetize :shipping_cents
  monetize :total_cents

  # MoneyRails is a Ruby gem that integrates the Money library with ActiveRecord,
  # allowing us to manage and manipulate money values in a clear and consistent way.
  #
  # This integration provides an easy way to handle fields that store monetary values,
  # by storing amounts as integers (in cents) in the database to avoid floating point errors,
  # and then presenting them as Money objects in the Ruby code.
  #
  # The `monetize` method is used here to declare which integer columns represent money.
  # For example, `monetize :subtotal_cents` tells MoneyRails that the `subtotal_cents`
  # column stores the subtotal amount in cents, and it will expose a corresponding
  # `subtotal` method that returns a Money object.
  #
  # This Money object supports many useful features:
  # - It stores amounts and associated currency together, ensuring accuracy and clarity.
  # - It allows for easy arithmetic operations, currency formatting, and comparison.
  # - It helps avoid common pitfalls with floating-point arithmetic by working with integer cents.
  #
  # By adding `monetize` on fields like `subtotal_cents`, `tax_cents`, `shipping_cents`,
  # and `total_cents`, the application can effectively encapsulate all monetary values,
  # improving readability, maintainability, and preventing bugs related to currency calculations.
  #
  # Overall, MoneyRails enhances the management of financial data by:
  # - Providing database-level precision and safety via integer columns.
  # - Offering convenience methods to handle money logic.
  # - Making currency representation explicit and consistent across the app.
  enum status: {
    pending: 0,
    processing: 1,
    shipped: 2,
    delivered: 3,
    cancelled: 4
  }

  validates :order_number, presence: true, uniqueness: true

  before_create :generate_order_number

  private

  def generate_order_number
    self.order_number = "ORD-#{SecureRandom.hex(4).upcase}"
  end
end
