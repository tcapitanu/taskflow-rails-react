source "https://rubygems.org"
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby "3.4.8"

# Core
gem "rails", "~> 8.1.2"
gem "pg", "~> 1.1"
gem "puma", "~> 6.0"
gem "bootsnap", require: false

# API
gem "rack-cors"
gem "active_model_serializers", "~> 0.10.0"

# Authentication & Authorization
gem "devise"
gem "devise-jwt"
gem "pundit"

# Utilities
gem "pagy"
gem "draper"

group :development, :test do
  gem "rspec-rails"
  gem "factory_bot_rails"
  gem "faker"
  gem "shoulda-matchers"
  gem "bullet"
  gem "byebug"
end

group :development do
  gem "annotate"
  # Windows timezone fix
  gem "tzinfo-data", platforms: [:windows, :jruby]
end