module Orders
  class Creator < ApplicationService
    attr_reader :customer, :cart_items, :shipping_address
    # attr_reader creates getter methods for the specified instance variables.
    # This means you can access @customer, @cart_items, and @shipping_address
    # outside the class but cannot modify them directly.

    def initialize(customer:, cart_items:, shipping_address:)
      # :customer, :cart_items, and :shipping_address are symbols.
      # Symbols are immutable, reusable constants represented internally by an integer.
      # They are often used as keys or identifiers.
      #
      # customer, cart_items, and shipping_address are variables (arguments here).
      # Variables hold values or objects that can change.
      # In this context, these variables are passed to the constructor and assigned to instance variables.
      #
      # You need the trailing colon in the constructor parameter list to specify keyword arguments.
      # Omitting the colon would mean the parameter is a positional argument, not a keyword argument.
      # For example, `customer:` expects a keyword argument `customer: value`.
      # customer: value --> value is expected to be an instance of the Customer model or a similar object
      # representing a customer.
      # It should contain customer-specific information required to create an order.
      # Without the colon, `customer` would be a normal parameter.
      # No, the parameters in the initialize method are not type declarations.
      # They are keyword arguments, which means that when you create an instance of this class,
      # you must provide values for these parameters using their names.
      # Ruby is dynamically typed, so these parameters do not enforce any specific type.
      # They simply require that the caller provide values associated with these keywords.
      # The comments explain what kind of objects are expected, but Ruby itself won't check or enforce these types.
      @customer = customer
      @cart_items = cart_items
      @shipping_address = shipping_address
      # Yes, @customer, @cart_items, and @shipping_address are instance variables.
      # Since attr_reader is used, these instance variables also have corresponding getter methods,
      # which means they can be accessed outside this class as attributes.
      # For example, order_creator.customer would return the @customer instance variable.
    end

    def call
      ActiveRecord::Base.transaction do
        # The `do .. end` syntax is used here to define a block that is passed to the `transaction` method.
        # This block contains the code that will be executed inside the database transaction.
        # When `ActiveRecord::Base.transaction` is called, it starts a transaction, then yields control to this block.
        # All the code inside the block runs in the context of that transaction.
        # If an exception is raised inside this block, the transaction will roll back automatically.
        # If the block completes successfully, the transaction is committed.
        # This ensures that all the database changes inside the block happen atomically.
        order = create_order
        create_order_items(order)
        update_inventory
        send_confirmation_email(order)
        order
        # Methods without arguments (e.g., update_inventory) generally operate on instance variables or internal state.
        # They don't need external input because all required data is already part of the object.
        # Methods with arguments (e.g., create_order_items(order)) require specific data to work on, often created or fetched earlier in the flow.
        # This combination helps clearly separate concerns:
        # - Methods with arguments allow passing in explicit data for flexibility and clarity.
        # - Methods without arguments encapsulate logic that uses existing context, improving readability and reusability.
        # No, methods with arguments do not require parentheses in Ruby.
        # You can call `create_order_items order` instead of `create_order_items(order)`.
        # However, using parentheses improves clarity and is recommended,
        # especially when passing multiple arguments or nested method calls.
      end
    rescue StandardError => earlier
      Rails.logger.error "Order creation failed: #{e.message}"
      raise
    end

    private

    def create_order
      Order.create!(
        customer: customer,
        shipping_address: shipping_address,
        subtotal: calculate_subtotal,
        tax: calculate_tax,
        shipping: calculate_shipping,
        total: calculate_total
      )
      # Order.create! is a method call to create and save a new Order record in the database.
      # The exclamation mark (!) indicates that this method will raise an exception if the record is invalid or the save fails.
      # The arguments passed to create! are key-value pairs that correspond to the attributes of the Order model.
      # For example, customer: customer sets the customer attribute to the value of the @customer instance variable.
      # Each argument assigns a value to an attribute of the new Order being created.
      # These attributes include:
      # - customer: the customer placing the order
      # - shipping_address: where the order should be delivered
      # - subtotal: the sum of item prices before tax and shipping
      # - tax: the calculated tax amount
      # - shipping: shipping cost
      # - total: the final amount including subtotal, tax, and shipping
      # If any required attribute is missing or validation fails, create! will raise an error, causing the transaction to rollback.
    end

    def create_order_items(order)
      cart_items.each do |item|
        OrderItem.create!(
          order: order,
          product_variant: item[:variant], # item[:variant] accesses the :variant key from the item hash.
          # This is expected to be an object representing a specific variant of a product,
          # such as a particular size or color.
          # Using item[:variant] here assigns the product_variant attribute of the OrderItem
          # to this specific variant, linking the order item to the exact product variant being purchased.
          quantity: item[:quantity],
          price: item[:variant].product.price
        )
      end
    end
  end
