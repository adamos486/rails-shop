Apartment.configure do |config|
  config.excluded_models = %w[Store User]
  config.tenant_names = -> { Store.pluck(:subdomain) }
end
