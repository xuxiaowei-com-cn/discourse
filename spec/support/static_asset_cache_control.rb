# frozen_string_literal: true

# Static assets are immutable for the lifetime of a test run (a single
# digest-stamped Ember build) but are served without a Cache-Control header,
# so Chromium re-validates every script chunk on each cold navigation. The
# soft-resetting Playwright driver keeps one browser context (and therefore
# one HTTP cache) alive per worker; an explicit max-age turns each example's
# first-navigation asset burst into pure cache hits instead of a queue of
# conditional GETs against the in-process Puma server.
class StaticAssetCacheControl
  ASSET_PATH = %r{\A(?:/[a-z0-9_-]+)?/assets/}

  def initialize(app)
    @app = app
  end

  def call(env)
    status, headers, body = @app.call(env)
    if status == 200 && ASSET_PATH.match?(env["PATH_INFO"].to_s)
      headers["Cache-Control"] = "public, max-age=3600"
    end
    [status, headers, body]
  end
end

RSpec.configure do |config|
  config.before(:suite) do
    # `Capybara.app` is a mutable `Rack::Builder` only once
    # action_dispatch/system_test_case has been loaded (i.e. when system
    # specs are part of the run). Rebuild it with the middleware declared
    # before the `map` statement - `Rack::Builder#use` called after `map`
    # consumes the mapping and breaks the builder - while keeping the same
    # builder semantics `set_subfolder` relies on for live remapping.
    if Capybara.app.is_a?(Rack::Builder)
      Capybara.app =
        Rack::Builder.new do
          use StaticAssetCacheControl
          map "/" do
            run Rails.application
          end
        end
    end
  end
end
