# frozen_string_literal: true

module FlipperTrail
  # Holds the global settings for the gem. Mutate it through {FlipperTrail.configure}.
  class Configuration
    # Maps a wrapped Flipper adapter's class name to the audit store it implies.
    INFERRED_STORAGE = {
      'Flipper::Adapters::ActiveRecord' => :active_record,
      'Flipper::Adapters::Mongo' => :mongoid
    }.freeze

    # @!attribute [rw] storage
    #   The audit store. Defaults to `:auto`, which is inferred from the Flipper
    #   adapter you wrap (`ActiveRecord` → `:active_record`, `Mongo` → `:mongoid`).
    #   Set it to `:active_record`, `:mongoid`, or any object responding to
    #   `#record`/`#query` to override the inference.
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
      @storage = :auto
      @actor_resolver = nil
      @system_actor = { type: 'system', id: nil, label: 'system' }
      @ignored_features = []
      @on_error = nil
      @raise_on_audit_error = false
      @inferred_storage = nil
    end

    # Records the audit store implied by a wrapped Flipper adapter. Used only when
    # `storage` is left as :auto; an explicit `storage` always takes precedence.
    # @api private
    def infer_storage_from(adapter)
      return unless storage == :auto

      @inferred_storage = INFERRED_STORAGE.fetch(adapter.class.name, :unknown)
    end

    def storage_backend
      @storage_backend ||= build_storage_backend(resolved_storage)
    end

    private

    def resolved_storage
      return storage unless storage == :auto

      case @inferred_storage
      when nil
        :active_record
      when :unknown
        raise ArgumentError,
              'FlipperTrail could not infer an audit store from the wrapped Flipper adapter. ' \
              'Set it explicitly, e.g. FlipperTrail.configure { |c| c.storage = :active_record } (or :mongoid).'
      else
        @inferred_storage
      end
    end

    def build_storage_backend(store)
      case store
      when :active_record
        require 'flipper_trail/storage/active_record'
        Storage::ActiveRecord.new
      when :mongoid
        require 'flipper_trail/storage/mongoid'
        Storage::Mongoid.new
      else
        return store if store.respond_to?(:record)

        raise ArgumentError, "Unknown FlipperTrail storage: #{store.inspect}"
      end
    end
  end
end
