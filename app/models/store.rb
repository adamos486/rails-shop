class Store < ApplicationRecord
  validates :name, presence: true
  validates :subdomain, presence: true, uniqueness: true

  after_create: :create_tenant
  # In Rails model callbacks and some method calls, you prefix method names with a colon (:) to indicate a symbol,
  # e.g. after_create :my_callback. This is used when passing method references, not when calling methods directly.
  private
  # The private keyword marks all methods defined below it as private,
  # meaning they can't be called with an explicit receiver from outside the class.

  def create_tenant
    Apartment::Tenant.create(subdomain: subdomain)
    # The :: double colon syntax in Ruby is used for namespace access.
    # It's used to call a method that belongs to a class or module, rather than an instance of that class.
    # In the line above: `Apartment::Tenant.create(subdomain: subdomain)`
    # - `Apartment` is likely a module or class
    # - `Tenant` is a class defined within that module/class
    # - The `create` method is being called on the `Tenant` class itself, not on an instance
    # The Tenant class is typically located in app/models/tenant.rb
  end
