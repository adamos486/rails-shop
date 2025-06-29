class Customer < ApplicationRecord
  has_many :order, dependent: :destroy
  has_many :addresses, dependent: :destroy
  # No colon on `has_many` because it's a method call with the association
  # name as a symbol argument (Ruby 1.9+ allows omitting the colon for symbol
  # arguments in this context).
  # The colon on `dependent` is used to specify a key-value pair in the
  # options hash passed to the `has_many` method.
  # # Yes, colons can also appear after a label in Ruby 2.2+ for numbered
  # parameters, as symbols for keys in keyword arguments, or when defining
  # hashes using the new "symbol key: value" syntax. Additionally, colons
  # appear after a label in Ruby's syntax for ternary operators or case
  # expressions.
  # # `dependent: :destroy` is an option passed to the `has_many` method
  # indicating that when a Customer record is destroyed, all associated
  # `order` records should also be destroyed.
  # # No, `:destroy` is not a function; it is a symbol.
  # In this context, `:destroy` is used as a value for the `dependent` key,
  # indicating the action to take on associated records.
  # The `dependent: :destroy` option tells Rails to automatically call the
  # `destroy` method on each associated `order` record when a `Customer` is
  # destroyed.
  # # No, `:destroy` is a symbol referencing a method name, not the method
  # itself. It tells Rails which method to call on the associated records when
  # the parent is destroyed, but it is not a direct reference or invocation of
  # the method.
  # Symbols in Ruby are lightweight, immutable identifiers often used as names
  # or keys.
  # They are prefixed with a colon, like `:symbol_name`, and are unique and
  # consistent throughout the program.
  #
  # Unlike strings, symbols with the same name are only stored once in memory,
  # making them more memory-efficient and faster to compare.
  #
  # Symbols are frequently used to represent method names, keys in hashes, or
  # options, like the `:destroy` symbol used in `dependent: :destroy`.
  #
  # For example:
  #   :name
  #   :age
  #   :destroy
  #
  # Symbols can be thought of as labels or identifiers rather than data.
  #
  # One key feature is that symbols are immutable, meaning once created, they
  # cannot be changed.
  #
  # Because of these properties, symbols are preferred over strings when you
  # need identifiers that do not change and need to be efficiently compared.
  validates :email, presence: true, uniqueness: true
  validates :first_name, :last_name, presence: true
end
