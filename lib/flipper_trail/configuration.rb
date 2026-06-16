# frozen_string_literal: true

module FlipperTrail
  # Holds the global settings for the gem. Mutate it through {FlipperTrail.configure}.
  class Configuration
    # @!attribute [rw] storage
    #   The storage backend: `:active_record`, `:mongoid`, or any object that
    #   responds to `#record` and `#query`.
    #   @return [Symbol, #record]
    # @!attribute [rw] actor_resolver
    #   A **zero-arity** callable returning the current actor when none is set on
    #   {Current}. It must take no arguments because it is also invoked off-request
    #   (console, background jobs) where there is no Rack env.
    #   @return [#call, nil]
    # @!attribute [rw] system_actor
    #   The actor attributed to changes when no other actor can be resolved.
    #   @return [Hash]
    # @!attribute [rw] ignored_features
    #   Feature keys whose changes are never recorded.
    #   @return [Array<String, Symbol>]
    # @!attribute [rw] on_error
    #   A callable `->(error, entry)` invoked when persisting an audit entry
    #   fails (unless {#raise_on_audit_error} is set). Defaults to warning on
    #   stderr.
    #   @return [#call, nil]
    # @!attribute [rw] raise_on_audit_error
    #   When `true`, a failed audit write re-raises instead of being swallowed,
    #   so the originating flag write fails too (fail-closed).
    #   @return [Boolean]
    attr_accessor :storage, :actor_resolver, :system_actor, :ignored_features,
                  :on_error, :raise_on_audit_error

    def initialize
      @storage = :active_record
      @actor_resolver = nil
      @system_actor = { type: 'system', id: nil, label: 'system' }
      @ignored_features = []
      @on_error = nil
      @raise_on_audit_error = false
    end

    def storage_backend
      @storage_backend ||= build_storage_backend
    end

    private

    def build_storage_backend
      case storage
      when :active_record
        require 'flipper_trail/storage/active_record'
        Storage::ActiveRecord.new
      when :mongoid
        require 'flipper_trail/storage/mongoid'
        Storage::Mongoid.new
      else
        return storage if storage.respond_to?(:record)

        raise ArgumentError, "Unknown FlipperTrail storage: #{storage.inspect}"
      end
    end
  end
end
