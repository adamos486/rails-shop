class Product < ApplicationRecord
  include MoneyRails::ActiveRecord::Monetizable
  # This line includes the MoneyRails::ActiveRecord::Monetizable module into the Product class.
  # By including this module, the Product model gains functionality related to handling money and currency,
  # making it easier to work with monetized fields.
  # MoneyRails is a Ruby gem that integrates the Money gem with ActiveRecord,
  # providing features like attribute monetization, currency formatting,
  # and validations specifically designed for monetary data.
  # The inclusion here means that in the Product class, you can define monetized attributes,
  # which will automatically handle conversions between integers (stored in the database) and Money objects (used in Ruby code).
  # This simplifies operations such as currency arithmetic, formatting, and ensures consistent handling of monetary values.
  monetize :price_cents
  # This line declares that the :price_cents attribute is a monetized field.
  # It tells MoneyRails to handle :price_cents as a monetary value, automatically converting it
  # to and from a Money object when accessed or assigned in Ruby code.
  # The database stores price_cents as an integer representing the amount in the smallest currency unit (e.g., cents).
  # This abstraction simplifies working with money by allowing you to use money-aware methods,
  # handle currency formatting, and perform arithmetic operations without manual conversions.
  has_many :product_variants, dependent: :destroy
  has_many :order_items, through: :product_variants
  has_many :inventory_items, through: :product_variants
  # The first line, `has_many :product_variants, dependent: :destroy`, sets up a one-to-many relationship
  # between the Product model and the ProductVariant model. This means that one product can have many variants,
  # like different sizes or colors. The `dependent: :destroy` part means if a product is deleted,
  # all its associated product variants are also automatically deleted from the database.

  # The second line, `has_many :order_items, through: :product_variants`, creates an indirect relationship.
  # It means the Product can be connected to many OrderItems through its ProductVariants.
  # OrderItems represent the actual items ordered by customers.
  # So, this allows you to access all order items for a product by going through its variants.

  # The third line, `has_many :inventory_items, through: :product_variants`, is similar.
  # It connects the Product to many InventoryItems through ProductVariants.
  # InventoryItems typically represent stock records keeping track of how many of each variant are available.
  # This lets you access the stock information for all variants of a product conveniently.
  validates :name, presence: true
  validates :price_cents, presence: true, numericality: { greater_than: 0 }
  # The line `validates :name, presence: true` ensures that the name attribute must be present when
  # creating or updating a Product. This means that a Product cannot be saved to the database
  # without a name, guaranteeing that every product has an identifying name.

  # The line `validates :price_cents, presence: true, numericality: { greater_than: 0 }` enforces two validations on
  # the price_cents attribute. First, it must be present (i.e., not nil), ensuring that every Product has a price.
  # Second, it must be a number greater than 0, which prevents free or negative prices from being saved,
  # helping maintain data integrity for the pricing of products.
  scope :active, -> { where(active: true) }
  scope :featured, -> { where(featured: true) }
  # The line `scope :active, -> { where(active: true) }` defines a named scope called `active`.
  # In Rails, a scope is a way to specify commonly used queries that can be reused.
  # Here, `active` will return all Product records where the `active` attribute is true.
  # Instead of writing `Product.where(active: true)` each time, you can simply use `Product.active` for cleaner and easier code.

  # Similarly, the line `scope :featured, -> { where(featured: true) }` defines another named scope called `featured`.
  # This scope will return all Products where the `featured` attribute is set to true.
  # It helps quickly find products that are marked as featured without having to write the query repeatedly.
end
