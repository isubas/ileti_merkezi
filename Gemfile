# frozen_string_literal: true

source 'https://rubygems.org'

git_source(:github) { |repo_name| "https://github.com/#{repo_name}" }

gemspec

group :development, :test do
  gem 'dotenv'
  gem 'pry'
  gem 'rake'
  # only the lint job needs it; its prism dependency breaks resolution on old rubies
  gem 'rubocop', require: false if RUBY_VERSION >= '3.1'
end

group :test do
  gem 'minitest'
  gem 'minitest-focus'
  gem 'minitest-reporters'
  gem 'simplecov', '>= 0.16.1', require: false
  gem 'vcr'
  gem 'webmock'
end
