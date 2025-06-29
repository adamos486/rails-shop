# Complete Rails Setup & Ecommerce Learning Guide for Shopify Staff Engineering (2025)

## Part 1: Optimal Ruby on Rails Development Environment Setup (Mac 2025)

### Recommended Version Manager: ASDF (2025 Best Practice)

**ASDF is the clear leader for 2025** - it's versatile, managing multiple languages (Ruby, Node.js, Python, Elixir) in one tool, making it perfect for polyglot developers like yourself. While rbenv remains popular, ASDF's extensibility and unified approach makes it the modern choice.

### Step 1: Install Prerequisites

```bash
# Install Xcode Command Line Tools
xcode-select --install

# Install Homebrew (if not already installed)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install essential dependencies
brew install coreutils curl git
```

### Step 2: Install ASDF Version Manager

```bash
# Install ASDF
brew install asdf

# Add to shell profile (for zsh - default on macOS)
echo -e "\n. $(brew --prefix asdf)/libexec/asdf.sh" >> ~/.zshrc
echo -e "\n. $(brew --prefix asdf)/etc/bash_completion.d/asdf.bash" >> ~/.zshrc

# Restart terminal or source the profile
source ~/.zshrc
```

### Step 3: Install Ruby with ASDF

```bash
# Add Ruby plugin
asdf plugin add ruby https://github.com/asdf-vm/asdf-ruby.git

# Install latest Ruby (3.4.1 as of Dec 2024)
asdf install ruby 3.4.1

# Set global Ruby version
asdf global ruby 3.4.1

# Verify installation
ruby -v  # Should show Ruby 3.4.1
```

### Step 4: Configure Gem Environment

```bash
# Configure gem installation (skip documentation for speed)
echo "gem: --no-document" >> ~/.gemrc

# Install essential gems
gem install bundler rails

# Install additional development tools
gem install rubocop solargraph
```

### Step 5: Install Node.js and Yarn (for Rails asset pipeline)

```bash
# Add Node.js plugin to ASDF
asdf plugin add nodejs https://github.com/asdf-vm/asdf-nodejs.git

# Install latest LTS Node.js
asdf install nodejs lts
asdf global nodejs lts

# Install Yarn
npm install -g yarn
```

### Step 6: Install Docker Desktop

```bash
# Install Docker Desktop for Mac
brew install --cask docker

# Start Docker Desktop (or launch from Applications)
# Verify Docker is running
docker --version
docker-compose --version
```

### Step 7: Development Tools Setup

```bash
# Install VS Code extensions for Rails development
code --install-extension rebornix.ruby
code --install-extension Shopify.ruby-lsp
code --install-extension bradlc.vscode-tailwindcss
code --install-extension ms-vscode.vscode-json

# Configure Git (if not already done)
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

## Part 2: Comprehensive Ecommerce Application - "RailsShop"

This project will cover **ALL** Rails concepts needed for Shopify staff engineering success, incorporating Shopify's architectural patterns and best practices.

### Project Architecture Overview

We'll build a multi-tenant ecommerce platform following Shopify's "podded architecture" concepts, implementing:

- **Multi-tenant stores** (like Shopify's merchant isolation)
- **Advanced Rails patterns** (Service Objects, Query Objects, Form Objects)
- **Scalable architecture** designed for high-volume traffic
- **Modern Rails conventions** (Rails 7+ with Hotwire, Turbo, Stimulus)

### Application Setup with Docker Compose

```bash
# Create new Rails application
rails new railsshop \
  --database=postgresql \
  --css=tailwind \
  --javascript=esbuild \
  --skip-test \
  --git

cd railsshop

# Create Docker Compose setup for development
```

### Docker Compose Configuration

Create a `docker-compose.yml` file in your project root:

```yaml
# docker-compose.yml
version: '3.8'

services:
  postgres:
    image: postgres:17
    environment:
      POSTGRES_DB: railsshop_development
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: password
      POSTGRES_HOST_AUTH_METHOD: trust
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
      - ./init.sql:/docker-entrypoint-initdb.d/init.sql
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 10s
      timeout: 5s
      retries: 5

  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"
    volumes:
      - redis_data:/data
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 10s
      timeout: 5s
      retries: 5

volumes:
  postgres_data:
  redis_data:
```

Create an `init.sql` file to set up test database:

```sql
-- init.sql
CREATE DATABASE railsshop_test;
GRANT ALL PRIVILEGES ON DATABASE railsshop_test TO postgres;
```

### Updated Database Configuration

Update `config/database.yml`:

```yaml
# config/database.yml
default: &default
  adapter: postgresql
  encoding: unicode
  host: localhost
  username: postgres
  password: password
  port: 5432
  pool: 25
  timeout: 5000
  prepared_statements: true
  advisory_locks: true

development:
  <<: *default
  database: railsshop_development

test:
  <<: *default
  database: railsshop_test

production:
  <<: *default
  database: railsshop_production
  username: railsshop
  password: <%= ENV["RAILSSHOP_DATABASE_PASSWORD"] %>
```

### Development Workflow

```bash
# Start all services
docker-compose up -d

# Check services are running
docker-compose ps

# Set up the database
bin/rails db:create db:migrate

# Install gems and run the application
bundle install
bin/rails server

# Stop services when done
docker-compose down

# Stop and remove all data (when you want to reset)
docker-compose down -v
```

### Enhanced Gemfile for Production-Ready Ecommerce

```ruby
# Gemfile additions for comprehensive ecommerce functionality

# Authentication & Authorization
gem 'devise'
gem 'pundit'

# Multi-tenancy (Shopify-style isolation)
gem 'apartment'

# Money handling (critical for ecommerce)
gem 'money-rails'

# Image processing
gem 'image_processing'

# Background jobs
gem 'sidekiq'
gem 'sidekiq-web'

# Performance & Caching
gem 'redis'
gem 'bootsnap', require: false

# API development
gem 'grape'
gem 'grape-entity'

# Testing (replacing default test framework)
group :development, :test do
  gem 'rspec-rails'
  gem 'factory_bot_rails'
  gem 'faker'
  gem 'pry-rails'
end

group :test do
  gem 'shoulda-matchers'
  gem 'webmock'
  gem 'vcr'
end

# Development tools
group :development do
  gem 'annotate'
  gem 'bullet'
  gem 'rubocop'
  gem 'brakeman'
end

# Deployment & Monitoring
gem 'newrelic_rpm'
gem 'rollbar'
```

## Part 3: Core Domain Models (Shopify-Inspired)

### 1. Multi-Tenant Architecture Setup

```ruby
# config/initializers/apartment.rb
Apartment.configure do |config|
  config.excluded_models = %w[Store User]
  config.tenant_names = lambda { Store.pluck(:subdomain) }
end

# app/models/store.rb
class Store < ApplicationRecord
  validates :name, presence: true
  validates :subdomain, presence: true, uniqueness: true

  after_create :create_tenant

  private

  def create_tenant
    Apartment::Tenant.create(subdomain)
  end
end
```

### 2. Core Ecommerce Models

```ruby
# app/models/product.rb
class Product < ApplicationRecord
  include MoneyRails::ActiveRecord::Monetizable

  monetize :price_cents

  has_many :product_variants, dependent: :destroy
  has_many :order_items, through: :product_variants
  has_many :inventory_items, through: :product_variants

  validates :name, presence: true
  validates :price_cents, presence: true, numericality: { greater_than: 0 }

  scope :active, -> { where(active: true) }
  scope :featured, -> { where(featured: true) }
end

# app/models/product_variant.rb
class ProductVariant < ApplicationRecord
  belongs_to :product
  has_many :order_items
  has_one :inventory_item

  validates :sku, presence: true, uniqueness: true
  validates :title, presence: true

  delegate :name, to: :product, prefix: true
end

# app/models/order.rb
class Order < ApplicationRecord
  include MoneyRails::ActiveRecord::Monetizable

  belongs_to :customer
  has_many :order_items, dependent: :destroy
  has_many :product_variants, through: :order_items

  monetize :subtotal_cents
  monetize :tax_cents
  monetize :shipping_cents
  monetize :total_cents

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

# app/models/order_item.rb
class OrderItem < ApplicationRecord
  include MoneyRails::ActiveRecord::Monetizable

  belongs_to :order
  belongs_to :product_variant

  monetize :price_cents
  monetize :total_cents

  validates :quantity, presence: true, numericality: { greater_than: 0 }
  validates :price_cents, presence: true

  before_save :calculate_total

  private

  def calculate_total
    self.total_cents = price_cents * quantity
  end
end

# app/models/customer.rb
class Customer < ApplicationRecord
  has_many :orders, dependent: :destroy
  has_many :addresses, dependent: :destroy

  validates :email, presence: true, uniqueness: true
  validates :first_name, :last_name, presence: true
end

# app/models/inventory_item.rb
class InventoryItem < ApplicationRecord
  belongs_to :product_variant

  validates :quantity, presence: true, numericality: { greater_than_or_equal_to: 0 }

  scope :in_stock, -> { where('quantity > 0') }
  scope :low_stock, ->(threshold = 10) { where('quantity <= ?', threshold) }
end
```

## Part 4: Advanced Rails Patterns (Shopify Engineering Style)

### 1. Service Objects for Business Logic

Service Objects encapsulate complex business logic and API integrations, keeping controllers thin and models focused on data relationships.

```ruby
# app/services/application_service.rb
class ApplicationService
  def self.call(*args, &block)
    new(*args, &block).call
  end
end

# app/services/orders/creator.rb
module Orders
  class Creator < ApplicationService
    attr_reader :customer, :cart_items, :shipping_address

    def initialize(customer:, cart_items:, shipping_address:)
      @customer = customer
      @cart_items = cart_items
      @shipping_address = shipping_address
    end

    def call
      ActiveRecord::Base.transaction do
        order = create_order
        create_order_items(order)
        update_inventory
        send_confirmation_email(order)
        order
      end
    rescue StandardError => e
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
    end

    def create_order_items(order)
      cart_items.each do |item|
        OrderItem.create!(
          order: order,
          product_variant: item[:variant],
          quantity: item[:quantity],
          price: item[:variant].product.price
        )
      end
    end

    def update_inventory
      InventoryUpdater.call(cart_items: cart_items)
    end

    def send_confirmation_email(order)
      OrderMailer.confirmation(order).deliver_later
    end

    def calculate_subtotal
      cart_items.sum { |item| item[:variant].product.price * item[:quantity] }
    end

    def calculate_tax
      TaxCalculator.call(subtotal: calculate_subtotal, address: shipping_address)
    end

    def calculate_shipping
      ShippingCalculator.call(cart_items: cart_items, address: shipping_address)
    end

    def calculate_total
      calculate_subtotal + calculate_tax + calculate_shipping
    end
  end
end

# app/services/inventory_updater.rb
class InventoryUpdater < ApplicationService
  attr_reader :cart_items

  def initialize(cart_items:)
    @cart_items = cart_items
  end

  def call
    cart_items.each do |item|
      inventory_item = item[:variant].inventory_item

      if inventory_item.quantity >= item[:quantity]
        inventory_item.decrement!(:quantity, item[:quantity])
      else
        raise InsufficientInventoryError,
              "Not enough stock for #{item[:variant].title}"
      end
    end
  end
end
```

### 2. Query Objects for Complex Database Operations

Query Objects encapsulate complex database queries, keeping models lean and making query logic reusable across the application.

```ruby
# app/queries/application_query.rb
class ApplicationQuery
  class << self
    delegate_missing_to :relation

    def call(...)
      new(...).call
    end

    private

    def relation
      model.all.extending(self::Scopes)
    end

    def model
      raise NotImplementedError, 'Subclasses must define model'
    end
  end
end

# app/queries/products_query.rb
class ProductsQuery < ApplicationQuery
  module Scopes
    def by_category(category)
      return self if category.blank?
      where(category: category)
    end

    def by_price_range(min_price, max_price)
      return self if min_price.blank? && max_price.blank?
      query = self
      query = query.where('price_cents >= ?', min_price.cents) if min_price.present?
      query = query.where('price_cents <= ?', max_price.cents) if max_price.present?
      query
    end

    def search(term)
      return self if term.blank?
      where('name ILIKE ? OR description ILIKE ?', "%#{term}%", "%#{term}%")
    end

    def active
      where(active: true)
    end

    def featured
      where(featured: true)
    end

    def in_stock
      joins(product_variants: :inventory_item)
        .where('inventory_items.quantity > 0')
        .distinct
    end
  end

  def initialize(filters = {})
    @filters = filters
  end

  def call
    self.class
        .active
        .by_category(@filters[:category])
        .by_price_range(@filters[:min_price], @filters[:max_price])
        .search(@filters[:search])
        .in_stock
  end

  private

  def self.model
    Product
  end
end

# app/queries/orders_analytics_query.rb
class OrdersAnalyticsQuery < ApplicationQuery
  module Scopes
    def by_date_range(start_date, end_date)
      where(created_at: start_date..end_date)
    end

    def by_status(status)
      return self if status.blank?
      where(status: status)
    end

    def revenue_by_day
      group('DATE(created_at)')
        .sum(:total_cents)
        .transform_values { |cents| Money.new(cents) }
    end

    def top_products(limit = 10)
      joins(:order_items)
        .joins('JOIN product_variants ON order_items.product_variant_id = product_variants.id')
        .joins('JOIN products ON product_variants.product_id = products.id')
        .group('products.name')
        .sum('order_items.quantity')
        .sort_by { |_, quantity| -quantity }
        .first(limit)
    end
  end

  def initialize(filters = {})
    @filters = filters
  end

  def call
    self.class
        .by_date_range(@filters[:start_date], @filters[:end_date])
        .by_status(@filters[:status])
  end

  private

  def self.model
    Order
  end
end
```

### 3. Form Objects for Complex Forms

Form Objects handle complex forms that span multiple models, providing validation and attribute coercion while keeping controllers clean.

```ruby
# app/forms/application_form.rb
class ApplicationForm
  include ActiveModel::Model
  include ActiveModel::Attributes
  include ActiveModel::Validations::Callbacks

  def self.call(attributes = {})
    form = new(attributes)
    return form unless form.valid?

    form.save
    form
  end

  def save
    raise NotImplementedError, 'Subclasses must implement save method'
  end

  def persisted?
    false
  end
end

# app/forms/checkout_form.rb
class CheckoutForm < ApplicationForm
  # Customer information
  attribute :email, :string
  attribute :first_name, :string
  attribute :last_name, :string
  attribute :phone, :string

  # Shipping address
  attribute :shipping_address_line_1, :string
  attribute :shipping_address_line_2, :string
  attribute :shipping_city, :string
  attribute :shipping_state, :string
  attribute :shipping_zip, :string
  attribute :shipping_country, :string

  # Payment information
  attribute :payment_token, :string
  attribute :payment_method, :string

  # Cart items (expecting array of hashes)
  attribute :cart_items, default: []

  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :first_name, :last_name, presence: true
  validates :shipping_address_line_1, :shipping_city, :shipping_state,
            :shipping_zip, :shipping_country, presence: true
  validates :payment_token, :payment_method, presence: true
  validates :cart_items, presence: true

  validate :cart_items_have_stock

  attr_reader :order, :customer

  def save
    ActiveRecord::Base.transaction do
      @customer = find_or_create_customer
      @order = create_order
      process_payment
      @order
    end
  end

  private

  def find_or_create_customer
    Customer.find_or_initialize_by(email: email).tap do |customer|
      customer.update!(
        first_name: first_name,
        last_name: last_name,
        phone: phone
      )
    end
  end

  def create_order
    Orders::Creator.call(
      customer: @customer,
      cart_items: normalized_cart_items,
      shipping_address: shipping_address_attributes
    )
  end

  def process_payment
    Payments::Processor.call(
      order: @order,
      payment_token: payment_token,
      payment_method: payment_method
    )
  end

  def shipping_address_attributes
    {
      line_1: shipping_address_line_1,
      line_2: shipping_address_line_2,
      city: shipping_city,
      state: shipping_state,
      zip: shipping_zip,
      country: shipping_country
    }
  end

  def normalized_cart_items
    cart_items.map do |item|
      {
        variant: ProductVariant.find(item['variant_id']),
        quantity: item['quantity'].to_i
      }
    end
  end

  def cart_items_have_stock
    return unless cart_items.present?

    normalized_cart_items.each do |item|
      inventory = item[:variant].inventory_item

      if inventory.quantity < item[:quantity]
        errors.add(:cart_items,
          "#{item[:variant].title} only has #{inventory.quantity} in stock")
      end
    end
  end
end
```

### 4. Decorators/Presenters for View Logic

```ruby
# app/decorators/application_decorator.rb
class ApplicationDecorator < SimpleDelegator
  def self.decorate(object)
    if object.respond_to?(:map)
      object.map { |item| new(item) }
    else
      new(object)
    end
  end

  private

  def helpers
    Rails.application.routes.url_helpers
  end
end

# app/decorators/product_decorator.rb
class ProductDecorator < ApplicationDecorator
  def display_price
    if price.currency.symbol.present?
      "#{price.currency.symbol}#{price.format(no_cents_if_whole: true)}"
    else
      price.format
    end
  end

  def stock_status
    return 'Out of Stock' if out_of_stock?
    return 'Low Stock' if low_stock?
    'In Stock'
  end

  def stock_status_class
    return 'text-red-600' if out_of_stock?
    return 'text-yellow-600' if low_stock?
    'text-green-600'
  end

  def featured_badge
    return unless featured?
    '<span class="bg-blue-100 text-blue-800 text-xs font-medium px-2.5 py-0.5 rounded">Featured</span>'.html_safe
  end

  def availability_text
    total_stock = product_variants.sum { |variant| variant.inventory_item&.quantity || 0 }

    case total_stock
    when 0
      'Out of stock'
    when 1..5
      "Only #{total_stock} left"
    else
      'In stock'
    end
  end

  private

  def out_of_stock?
    product_variants.all? { |variant| variant.inventory_item&.quantity&.zero? }
  end

  def low_stock?
    total_stock = product_variants.sum { |variant| variant.inventory_item&.quantity || 0 }
    total_stock > 0 && total_stock <= 5
  end
end

# app/decorators/order_decorator.rb
class OrderDecorator < ApplicationDecorator
  def display_total
    total.format
  end

  def status_badge
    case status
    when 'pending'
      '<span class="bg-yellow-100 text-yellow-800 text-xs font-medium px-2.5 py-0.5 rounded">Pending</span>'
    when 'processing'
      '<span class="bg-blue-100 text-blue-800 text-xs font-medium px-2.5 py-0.5 rounded">Processing</span>'
    when 'shipped'
      '<span class="bg-purple-100 text-purple-800 text-xs font-medium px-2.5 py-0.5 rounded">Shipped</span>'
    when 'delivered'
      '<span class="bg-green-100 text-green-800 text-xs font-medium px-2.5 py-0.5 rounded">Delivered</span>'
    when 'cancelled'
      '<span class="bg-red-100 text-red-800 text-xs font-medium px-2.5 py-0.5 rounded">Cancelled</span>'
    end.html_safe
  end

  def formatted_created_at
    created_at.strftime('%B %d, %Y at %I:%M %p')
  end

  def items_summary
    "#{order_items.count} item#{'s' if order_items.count != 1}"
  end
end
```

## Part 5: Modern Rails Controllers with Hotwire

```ruby
# app/controllers/application_controller.rb
class ApplicationController < ActionController::Base
  before_action :set_current_store
  around_action :switch_tenant

  private

  def set_current_store
    subdomain = request.subdomain
    @current_store = Store.find_by(subdomain: subdomain)

    unless @current_store
      render plain: 'Store not found', status: :not_found
    end
  end

  def switch_tenant
    if @current_store
      Apartment::Tenant.switch(@current_store.subdomain) do
        yield
      end
    else
      yield
    end
  end
end

# app/controllers/products_controller.rb
class ProductsController < ApplicationController
  before_action :set_product, only: [:show]

  def index
    @products = ProductDecorator.decorate(
      ProductsQuery.call(filter_params).page(params[:page])
    )

    respond_to do |format|
      format.html
      format.turbo_stream # For infinite scroll/filtering
    end
  end

  def show
    @product = ProductDecorator.new(@product)
    @related_products = ProductDecorator.decorate(
      ProductsQuery.call(category: @product.category).limit(4)
    )
  end

  private

  def set_product
    @product = Product.find(params[:id])
  end

  def filter_params
    params.permit(:category, :min_price, :max_price, :search, :page)
  end
end

# app/controllers/checkout_controller.rb
class CheckoutController < ApplicationController
  def show
    @checkout_form = CheckoutForm.new
    @cart_items = session[:cart_items] || []
    @cart_total = calculate_cart_total
  end

  def create
    @checkout_form = CheckoutForm.new(checkout_params)

    if @checkout_form.valid? && @checkout_form.save
      session[:cart_items] = []
      redirect_to order_path(@checkout_form.order),
                  notice: 'Order created successfully!'
    else
      @cart_items = session[:cart_items] || []
      @cart_total = calculate_cart_total
      render :show, status: :unprocessable_entity
    end
  end

  private

  def checkout_params
    params.require(:checkout_form).permit(
      :email, :first_name, :last_name, :phone,
      :shipping_address_line_1, :shipping_address_line_2,
      :shipping_city, :shipping_state, :shipping_zip, :shipping_country,
      :payment_token, :payment_method,
      cart_items: [:variant_id, :quantity]
    )
  end

  def calculate_cart_total
    # Implementation for cart total calculation
  end
end
```

## Part 6: Testing Strategy (RSpec + Best Practices + Docker)

```ruby
# spec/rails_helper.rb
require 'spec_helper'
ENV['RAILS_ENV'] ||= 'test'
require_relative '../config/environment'

abort("Rails is running in production mode!") if Rails.env.production?
require 'rspec/rails'

Dir[Rails.root.join('spec', 'support', '**', '*.rb')].sort.each { |f| require f }

RSpec.configure do |config|
  config.fixture_path = "#{::Rails.root}/spec/fixtures"
  config.use_transactional_fixtures = true
  config.infer_spec_type_from_file_location!
  config.filter_rails_from_backtrace!

  # Include FactoryBot methods
  config.include FactoryBot::Syntax::Methods

  # Shoulda Matchers configuration
  config.include(Shoulda::Matchers::ActiveModel, type: :model)
  config.include(Shoulda::Matchers::ActiveRecord, type: :model)

  # Database cleaner for Docker PostgreSQL
  config.before(:suite) do
    DatabaseCleaner.strategy = :transaction
    DatabaseCleaner.clean_with(:truncation)
  end

  config.around(:each) do |example|
    DatabaseCleaner.cleaning do
      example.run
    end
  end
end

# Docker test environment configuration
RSpec.configure do |config|
  config.before(:suite) do
    # Ensure Docker services are running for tests
    system('docker-compose up -d postgres redis')
    sleep 2 # Wait for services to be ready
  end
end
```

### Test Database Setup with Docker

```bash
# Create test-specific Docker Compose override
# docker-compose.test.yml
version: '3.8'

services:
  postgres:
    environment:
      POSTGRES_DB: railsshop_test
    ports:
      - "5433:5432"  # Different port for test isolation

# Run tests with isolated database
docker-compose -f docker-compose.yml -f docker-compose.test.yml up -d postgres
RAILS_ENV=test bin/rails db:create db:migrate
bundle exec rspec
```

# spec/factories/products.rb
FactoryBot.define do
  factory :product do
    name { Faker::Commerce.product_name }
    description { Faker::Lorem.paragraph }
    price { Faker::Commerce.price }
    category { Faker::Commerce.department }
    active { true }
    featured { false }

    after(:create) do |product|
      create(:product_variant, product: product)
    end
  end
end

# spec/services/orders/creator_spec.rb
RSpec.describe Orders::Creator, type: :service do
  let(:customer) { create(:customer) }
  let(:product_variant) { create(:product_variant) }
  let(:cart_items) do
    [{ variant: product_variant, quantity: 2 }]
  end
  let(:shipping_address) { build(:address) }

  subject(:service) do
    described_class.new(
      customer: customer,
      cart_items: cart_items,
      shipping_address: shipping_address
    )
  end

  describe '#call' do
    it 'creates an order with correct attributes' do
      order = service.call

      expect(order).to be_persisted
      expect(order.customer).to eq(customer)
      expect(order.order_items.count).to eq(1)
    end

    it 'updates inventory correctly' do
      initial_quantity = product_variant.inventory_item.quantity

      service.call

      expect(product_variant.inventory_item.reload.quantity)
        .to eq(initial_quantity - 2)
    end

    context 'when insufficient inventory' do
      before do
        product_variant.inventory_item.update!(quantity: 1)
      end

      it 'raises InsufficientInventoryError' do
        expect { service.call }.to raise_error(InsufficientInventoryError)
      end
    end
  end
end

# spec/queries/products_query_spec.rb
RSpec.describe ProductsQuery, type: :query do
  let!(:electronics) { create(:product, category: 'Electronics', price: 299.99) }
  let!(:clothing) { create(:product, category: 'Clothing', price: 49.99) }
  let!(:expensive_item) { create(:product, category: 'Electronics', price: 999.99) }

  describe '#call' do
    context 'when filtering by category' do
      it 'returns products in specified category' do
        result = described_class.call(category: 'Electronics')

        expect(result).to include(electronics, expensive_item)
        expect(result).not_to include(clothing)
      end
    end

    context 'when filtering by price range' do
      it 'returns products within price range' do
        result = described_class.call(
          min_price: Money.new(5000), # $50
          max_price: Money.new(30000)  # $300
        )

        expect(result).to include(electronics, clothing)
        expect(result).not_to include(expensive_item)
      end
    end
  end
end
```

## Part 7: Performance & Scaling Considerations

### Database Optimization

```ruby
# config/database.yml - Optimized for development
development:
  adapter: postgresql
  encoding: unicode
  database: railsshop_development
  username: postgres
  password:
  host: localhost
  port: 5432
  pool: 25
  timeout: 5000
  # Performance optimizations
  prepared_statements: true
  advisory_locks: true

# Add database indexes for common queries
class AddPerformanceIndexes < ActiveRecord::Migration[7.1]
  def change
    # Product search indexes
    add_index :products, [:active, :featured]
    add_index :products, [:category, :active]
    add_index :products, :price_cents

    # Order analytics indexes
    add_index :orders, [:created_at, :status]
    add_index :orders, :customer_id

    # Inventory tracking
    add_index :inventory_items, [:product_variant_id, :quantity]

    # Full-text search (PostgreSQL specific)
    execute <<-SQL
      CREATE INDEX products_search_idx ON products
      USING gin(to_tsvector('english', name || ' ' || description));
    SQL
  end
end
```

### Caching Strategy

```ruby
# app/models/concerns/cacheable.rb
module Cacheable
  extend ActiveSupport::Concern

  class_methods do
    def cache_key_for_collection(collection)
      "#{model_name.cache_key}/collection-#{collection.cache_key_with_version}"
    end
  end

  def cached_associated_products
    Rails.cache.fetch("#{cache_key_with_version}/associated_products", expires_in: 1.hour) do
      # Expensive query here
      ProductsQuery.call(category: category).limit(10).to_a
    end
  end
end

# app/controllers/products_controller.rb
class ProductsController < ApplicationController
  def index
    @products = Rails.cache.fetch(cache_key_for_products, expires_in: 30.minutes) do
      ProductDecorator.decorate(
        ProductsQuery.call(filter_params).includes(:product_variants, :inventory_items)
      )
    end
  end

  private

  def cache_key_for_products
    "products/#{Digest::MD5.hexdigest(filter_params.to_s)}/#{Product.maximum(:updated_at)}"
  end
end
```

### Background Jobs for Scalability

```ruby
# app/jobs/inventory_update_job.rb
class InventoryUpdateJob < ApplicationJob
  queue_as :default

  def perform(product_variant_id, quantity_change)
    product_variant = ProductVariant.find(product_variant_id)
    inventory_item = product_variant.inventory_item

    inventory_item.with_lock do
      inventory_item.update!(
        quantity: inventory_item.quantity + quantity_change
      )
    end

    # Notify admin if low stock
    if inventory_item.quantity <= 5
      AdminMailer.low_stock_alert(inventory_item).deliver_now
    end
  end
end

# app/jobs/order_confirmation_job.rb
class OrderConfirmationJob < ApplicationJob
  queue_as :critical

  def perform(order_id)
    order = Order.find(order_id)

    # Send customer confirmation
    OrderMailer.confirmation(order).deliver_now

    # Update analytics
    Analytics::OrderCreatedService.call(order)

    # Third-party integrations
    ThirdParty::ShippingService.call(order)
  end
end
```

## Part 8: Learning Path & Practice Exercises

### Week 1-2: Foundation
1. **Setup Development Environment** - Complete Part 1 with Docker Compose
2. **Build Basic Models** - Create Product, Order, Customer models
3. **Implement Basic CRUD** - Products catalog with simple forms
4. **Add Authentication** - Devise setup for admin users
5. **Docker Management** - Learn container lifecycle and data persistence

### Docker Development Commands

```bash
# Essential Docker commands for daily development
docker-compose up -d          # Start services in background
docker-compose logs postgres  # View PostgreSQL logs
docker-compose logs redis     # View Redis logs
docker-compose restart postgres # Restart just PostgreSQL
docker-compose exec postgres psql -U postgres -d railsshop_development # Connect to DB

# Database operations
bin/rails db:create           # Create databases
bin/rails db:migrate          # Run migrations
bin/rails db:seed            # Seed data
bin/rails db:reset           # Reset database completely

# Backup and restore (for production-like workflows)
docker-compose exec postgres pg_dump -U postgres railsshop_development > backup.sql
docker-compose exec -T postgres psql -U postgres railsshop_development < backup.sql
```

### Week 3-4: Advanced Patterns
1. **Implement Service Objects** - Order creation workflow
2. **Add Query Objects** - Product filtering and search
3. **Create Form Objects** - Complex checkout form
4. **Build Decorators** - Product and order presentation logic

### Week 5-6: Scaling Features
1. **Multi-tenancy Setup** - Store isolation with Apartment
2. **Performance Optimization** - Caching, indexing, N+1 prevention
3. **Background Jobs** - Sidekiq for email and inventory updates
4. **API Development** - RESTful API with Grape

### Week 7-8: Production Readiness
1. **Comprehensive Testing** - RSpec test suite with >90% coverage
2. **Security Implementation** - Authorization with Pundit
3. **Monitoring & Logging** - NewRelic, Rollbar integration
4. **Docker Production Setup** - Multi-stage builds, optimization
5. **Deployment Preparation** - Container orchestration, environment configuration

### Production Docker Configuration

Create a production-ready `Dockerfile`:

```dockerfile
# Dockerfile
FROM ruby:3.4.4-alpine AS base

# Install system dependencies
RUN apk add --no-cache \
    build-base \
    postgresql-dev \
    nodejs \
    yarn \
    git \
    curl

WORKDIR /app

# Install gems
COPY Gemfile Gemfile.lock ./
RUN bundle config --global frozen 1 && \
    bundle install --without development test

# Install JavaScript dependencies
COPY package.json yarn.lock ./
RUN yarn install --frozen-lockfile

# Copy application code
COPY . .

# Precompile assets
RUN RAILS_ENV=production \
    SECRET_KEY_BASE=dummy \
    bin/rails assets:precompile

# Production image
FROM ruby:3.4.4-alpine AS production

RUN apk add --no-cache postgresql-dev

WORKDIR /app

# Copy built application from base stage
COPY --from=base /usr/local/bundle /usr/local/bundle
COPY --from=base /app /app

# Create non-root user
RUN addgroup -g 1000 rails && \
    adduser -D -u 1000 -G rails rails && \
    chown -R rails:rails /app

USER rails

EXPOSE 3000

CMD ["bin/rails", "server", "-b", "0.0.0.0"]
```

Production `docker-compose.prod.yml`:

```yaml
# docker-compose.prod.yml
version: '3.8'

services:
  web:
    build: .
    ports:
      - "3000:3000"
    environment:
      RAILS_ENV: production
      DATABASE_URL: postgresql://postgres:password@postgres:5432/railsshop_production
      REDIS_URL: redis://redis:6379/0
    depends_on:
      - postgres
      - redis
    restart: unless-stopped

  postgres:
    image: postgres:17
    environment:
      POSTGRES_DB: railsshop_production
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: password
    volumes:
      - postgres_prod_data:/var/lib/postgresql/data
    restart: unless-stopped

  redis:
    image: redis:7-alpine
    volumes:
      - redis_prod_data:/data
    restart: unless-stopped

  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/conf.d/default.conf
      - ./ssl:/etc/nginx/ssl
    depends_on:
      - web
    restart: unless-stopped

volumes:
  postgres_prod_data:
  redis_prod_data:
```

## Part 9: Shopify-Specific Concepts to Master

### 1. Modular Monolith Architecture
Understand Shopify's domain-driven approach: "We did split our code in domains, but that's about all we split. Traditionally, we'd see no link between domains besides public or internal APIs. But our database is still common for all domains."

```ruby
# Organize code by business domains
app/
  domains/
    catalog/
      models/
      services/
      queries/
    orders/
      models/
      services/
      queries/
    inventory/
      models/
      services/
      queries/
```

### 2. Podded Architecture Simulation
Implement tenant isolation that simulates Shopify's approach to scaling:

```ruby
# Each "pod" represents a subset of merchants
class Pod
  def self.for_store(store)
    pod_number = store.id % ENV.fetch('POD_COUNT', 4).to_i
    "pod_#{pod_number}"
  end
end
```

### 3. High-Volume Transaction Handling
Design for Black Friday-level scale with:
- **Optimistic locking** for inventory updates
- **Circuit breakers** for external service calls
- **Rate limiting** for API endpoints
- **Database connection pooling** optimization

## Part 10: Success Metrics & Assessment

By completion, you should demonstrate mastery of:

✅ **Rails Architecture Patterns**
- Service Objects for business logic
- Query Objects for complex database operations
- Form Objects for multi-model forms
- Decorators for presentation logic

✅ **Shopify-Style Engineering**
- Multi-tenant architecture understanding
- Domain-driven code organization
- Performance optimization techniques
- Scalability planning and implementation

✅ **Production-Ready Development**
- Comprehensive test coverage (models, services, controllers)
- Database optimization and indexing
- Caching strategies implementation
- Background job processing

✅ **Modern Rails Practices**
- Rails 7+ with Hotwire/Turbo
- API development with proper serialization
- Security best practices with authorization
- Monitoring and error tracking integration

✅ **Docker & Container Proficiency**
- Docker Compose for development environments
- Multi-stage Docker builds for production
- Container orchestration understanding
- Database persistence and backup strategies
- Development-to-production parity

✅ **DevOps Integration**
- Containerized development workflow
- Environment-specific configurations
- Docker-based testing strategies
- Production deployment with containers

### Docker-Specific Skills Assessment

By the end of this guide, you should be able to:

- **Set up development environments** using Docker Compose
- **Manage database containers** with proper data persistence
- **Handle container networking** between Rails, PostgreSQL, and Redis
- **Debug containerized applications** using logs and exec commands
- **Optimize Docker images** for production deployment
- **Understand container orchestration** principles for scaling

This comprehensive guide provides everything needed to build production-level ecommerce applications using Rails patterns that directly align with Shopify's engineering practices and scale requirements, while leveraging modern containerization for development efficiency and production reliability.
