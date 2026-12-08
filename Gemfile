# frozen_string_literal: true

source 'https://rubygems.org'

group :development do
  gem 'guard'
  gem 'guard-rspec', require: false
  # ffi 1.17+ native gems require RubyGems 3.3.22+, but Ruby 3.0 ships RubyGems 3.2.
  # Pulled in via guard -> listen -> rb-inotify on Linux.
  gem 'ffi', '< 1.17'
end

group :development, :test do
  gem 'rubocop'
  gem 'rubocop-rspec'
  # prism 2.x ships native gems that require Ruby 3.3+ (and RubyGems 3.3.22+).
  # Pulled in via rubocop-ast; keep 1.x so Ruby 3.0 CI can install.
  gem 'prism', '< 2'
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
