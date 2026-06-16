# frozen_string_literal: true

require "flipper_trail/version"
require "flipper_trail/configuration"
require "flipper_trail/current"
require "flipper_trail/actor"
require "flipper_trail/entry"

module FlipperTrail
  class << self
    def configuration
      @configuration ||= Configuration.new
    end

    def configure
      yield configuration
    end

    def reset!
      @configuration = nil
      @recorder = nil
      Current.reset if defined?(Current)
    end
  end
end
