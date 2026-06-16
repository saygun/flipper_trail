# frozen_string_literal: true

require 'flipper_trail/version'
require 'flipper_trail/configuration'
require 'flipper_trail/current'
require 'flipper_trail/actor'
require 'flipper_trail/entry'
require 'flipper_trail/recorder'
require 'flipper_trail/adapter'
require 'flipper_trail/middleware'

# Records an append-only audit trail of Flipper feature-flag changes — who
# changed what, when, and the before/after state — via an adapter decorator.
# {configure} it once, then query it with {history}.
module FlipperTrail
  class << self
    # The memoized global configuration.
    #
    # @return [Configuration] the shared configuration instance
    def configuration
      @configuration ||= Configuration.new
    end

    # The memoized global recorder that builds and persists audit entries.
    #
    # @return [Recorder] the shared recorder instance
    def recorder
      @recorder ||= Recorder.new
    end

    # Wrap a Flipper adapter so every write through it is audited.
    #
    # Shorthand for FlipperTrail::Adapter.new(adapter); pass the result to Flipper's config.adapter.
    #
    # @param adapter [Object] the real Flipper adapter to decorate
    # @param recorder [FlipperTrail::Recorder, nil] optional recorder override (mainly for tests)
    # @return [FlipperTrail::Adapter] the audit decorator to give to +config.adapter+
    # @example
    #   Flipper.configure { |c| c.adapter { FlipperTrail.wrap(Flipper::Adapters::ActiveRecord.new) } }
    def wrap(adapter, recorder: nil)
      Adapter.new(adapter, recorder: recorder)
    end

    # Configures the gem by yielding the global {Configuration}.
    #
    # @yieldparam config [Configuration] the configuration to mutate
    # @return [void]
    #
    # @example
    #   FlipperTrail.configure do |config|
    #     config.storage = :active_record
    #     config.actor_resolver = -> { Current.user }
    #   end
    def configure
      yield configuration
    end

    # Queries the audit trail through the configured storage backend.
    #
    # @param filters [Hash] optional filters
    # @option filters [String] :feature only entries for this feature key
    # @option filters [String] :actor_id only entries by this actor id
    # @option filters [Time] :since only entries created at or after this time
    # @option filters [Time] :until only entries created at or before this time
    # @option filters [Integer] :limit maximum number of entries (default 100)
    # @return [Array<Entry>] the matching audit entries, newest first
    #
    # @example
    #   FlipperTrail.history(feature: "search", limit: 10)
    def history(**filters)
      configuration.storage_backend.query(
        feature: filters[:feature],
        actor_id: filters[:actor_id],
        since: filters[:since],
        until_time: filters[:until],
        limit: filters[:limit] || 100
      )
    end

    # The actor the recorder would attribute a change to right now.
    #
    # @return [Actor, nil] the resolved actor, or nil when none is set
    def current_actor
      recorder.current_actor
    end

    # Resets the memoized configuration, recorder, and per-request actor.
    #
    # @return [void]
    def reset!
      @configuration = nil
      @recorder = nil
      Current.reset if defined?(Current)
    end
  end
end

require 'flipper_trail/railtie' if defined?(Rails::Railtie)
