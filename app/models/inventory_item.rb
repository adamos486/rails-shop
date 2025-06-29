class InventoryItem < ApplicationRecord
  belongs_to :product_variant

  validates :quantity, presence: true, numericality: {
    greater_than_or_equal_to: 0 }

  scope :in_stock, -> { where('quantity > 0') }
  scope :low_stock, -> (threshold = 10) { where('quantity <= ?', threshold) }
  # Scopes in Rails are essentially custom queries that you can chain on yourm
  # models.
  # They are defined using the `scope` method, taking a name and a lambda that
  # returns an ActiveRecord::Relation.
  #
  # For example, the `low_stock` scope here accepts an optional parameter
  # `threshold` with a default value of 10.
  # When you call InventoryItem.low_stock, it checks for items whose quantity
  # is less than or equal to 10 by default.
  # You can also specify a different threshold like InventoryItem.low_stock(5),
  # and it will adjust the query accordingly.
  #
  # The `(threshold = 10)` is a default argument in the lambda; if you don't
  # provide an argument, it uses 10.
  # This parameter is then plugged into the SQL condition ('quantity <= ?') to
  # filter results dynamically.
  # Yes, exactly! In the `in_stock` scope on line 7, there are no parameters,
  # so you just call it without any arguments like `InventoryItem.in_stock`.
  # For the `low_stock` scope on line 8, you can pass a parameter like
  # `InventoryItem.low_stock(5)` or leave it empty to use the default threshold
  # of 10, as explained above.
  # This flexibility allows you to write dynamic queries that can be customized
  # or used with default values depending on your needs.
end
