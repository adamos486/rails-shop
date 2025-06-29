# The Tenant model represents a single tenant in the multi-tenancy setup.
# In this application, tenants are identified by subdomains and are created
# via the `Store` model.
#
# By default, any data associated with this model will be stored within the
# schema of the currently active tenant. If you need this model to be
# accessible globally (i.e., from the `public` schema), you must add "Tenant"
# to the list of excluded models in your Apartment gem configuration.
#
# Example configuration in `config/initializers/apartment.rb`:
#
# Apartment.configure do |config|
#   # To make the Tenant model global:
#   # config.excluded_models = %w{ Store Tenant }
#
#   # To use the Store model to define which tenants exist:
#   config.tenant_model_name = 'Store'
# end
#
class Tenant < ApplicationRecord
  # Add tenant-specific attributes and associations here.
  # For example, a tenant might have its own users or settings.
end
