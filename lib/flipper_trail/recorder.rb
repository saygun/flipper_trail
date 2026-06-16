# frozen_string_literal: true

require 'flipper_trail/actor'
require 'flipper_trail/entry'

module FlipperTrail
  class Recorder
    def record(feature_name:, operation:, gate_name:, before:, after:)
      feature_name = feature_name.to_s
      return if config.ignored_features.map(&:to_s).include?(feature_name)
      return if before == after

      entry = Entry.new(
        feature_name: feature_name,
        operation: operation,
        gate_name: gate_name&.to_s,
        before: before,
        after: after,
        actor: current_actor,
        created_at: Time.now
      ).freeze
      persist(entry)
      entry
    end

    def current_actor
      raw = Current.actor || config.actor_resolver&.call || config.system_actor
      Actor.wrap(raw)
    end

    private

    # Audit-write failures must never break the flag write that already succeeded.
    # Swallow + route to on_error by default; opt into fail-closed via raise_on_audit_error.
    def persist(entry)
      config.storage_backend.record(entry)
    rescue StandardError => e
      raise if config.raise_on_audit_error

      handler = config.on_error
      handler ? handler.call(e, entry) : warn("[flipper_trail] audit write failed: #{e.class}: #{e.message}")
    end

    def config
      FlipperTrail.configuration
    end
  end
end
