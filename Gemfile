# frozen_string_literal: true

source 'https://rubygems.org'

group :development do
  gem 'guard'
  gem 'guard-rspec', require: false
end

group :development, :test do
  gem 'rubocop'
  gem 'rubocop-rspec'
end

group :test do
  # faker 3.6+ and i18n 1.15+ require Ruby 3.1+; keep them resolvable on Ruby 3.0
  gem 'faker', '< 3.6'
  gem 'i18n', '< 1.15'
  gem 'simplecov'
  gem 'webmock'
  gem 'yard'
end

gemspec
