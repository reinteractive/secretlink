source "https://rubygems.org"

ruby File.read(File.join(File.dirname(__FILE__), ".ruby-version")).strip

gem "rails", "~> 8.1.4"

gem "benchmark", require: false
gem "ostruct", require: false

#gem "attr_encrypted"
gem "attr_encrypted", "~> 4.2.0"
gem "bootstrap-sass", "~> 3.4.1"
gem "bootstrap-scss"
gem "carrierwave"
gem "email_validator"
gem "jbuilder" #, "~> 2.5"
gem "jquery-rails"
gem "omniauth-google-oauth2"
gem 'omniauth-rails_csrf_protection'
gem "pg"
gem "pickadate-rails"
gem 'uglifier', '>= 1.3.0'
gem "simple_form"
gem "logstasher", "~> 0.6.5"
gem 'puma', '~> 8.2.1'
gem "recaptcha"
gem "sassc-rails"
gem "nokogiri", platform: :ruby

gem "bugsnag"
gem "okcomputer"
gem "skylight"
gem 'rails_12factor', group: :production

gem 'sdoc', '~> 2.6.1', group: :doc

group :development do
  gem "better_errors"
  gem "brakeman", require: false
  gem "rubocop"
  # Access an IRB console on exception pages or by using <%= console %> in views
  gem 'web-console'
  gem 'listen', '~> 3.5'
  gem 'spring-watcher-listen', '~> 2.1.0'
  gem 'binding_of_caller'
end

group :test do
  gem "capybara"
  gem "capybara-selenium"
  gem "rspec-rails"
  gem "factory_bot"
  gem "database_cleaner"
  gem "faker"
  gem "launchy"
  gem "show_me_the_cookies", '~> 5.0.1'
  gem "timecop"
end

group :development, :test do
  gem "byebug"
  gem "dotenv-rails"
  gem 'simplecov'
  gem 'rubocop-performance'
  gem 'rubocop-rails'
end

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem 'tzinfo-data', platforms: [:mingw, :mswin, :x64_mingw, :jruby]

gem 'unicorn'
