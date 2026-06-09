# frozen_string_literal: true

lib = File.expand_path("lib", __dir__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require "capybara/playwright/version"

Gem::Specification.new do |spec|
  spec.name = "capybara-playwright-driver"
  spec.version = Capybara::Playwright::VERSION

  spec.authors = ["YusukeIwaki"]
  spec.email = ["q7w8e9w8q7w8e9@yahoo.co.jp"]

  spec.summary = "Playwright driver for Capybara"
  spec.homepage = "https://github.com/YusukeIwaki/capybara-playwright-driver"
  spec.license = "MIT"

  # Vendored under vendor/gems for Discourse system tests. Use a static,
  # __dir__-relative glob rather than `git ls-files` so the gemspec resolves
  # identically regardless of the working directory or whether git is
  # available at bundle-eval time.
  spec.files = Dir.chdir(__dir__) { Dir.glob("lib/**/*.rb") + %w[LICENSE.txt README.md] }
  spec.require_paths = ["lib"]

  spec.required_ruby_version = ">= 2.4"
  spec.add_dependency "addressable"
  spec.add_dependency "capybara"
  spec.add_dependency "playwright-ruby-client", ">= 1.16.0"
end
