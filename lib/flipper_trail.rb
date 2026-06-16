# frozen_string_literal: true

require "flipper_trail/version"
require "flipper_trail/configuration"
require "flipper_trail/current"
require "flipper_trail/actor"
require "flipper_trail/entry"
require "flipper_trail/recorder"
require "flipper_trail/adapter"
require "flipper_trail/middleware"

module FlipperTrail
  class << self
    def configuration
      @configuration ||= Configuration.new
    end

    def recorder
      @recorder ||= Recorder.new
    end

    def configure
      yield configuration
    end

    def history(**filters)
      configuration.storage_backend.query(
        feature: filters[:feature],
        actor_id: filters[:actor_id],
        since: filters[:since],
        until_time: filters[:until],
        limit: filters[:limit] || 100
      )
    end

    def current_actor
      recorder.current_actor
    end

    def reset!
      @configuration = nil
      @recorder = nil
      Current.reset if defined?(Current)
    end
  end
end

require "flipper_trail/railtie" if defined?(::Rails::Railtie)
