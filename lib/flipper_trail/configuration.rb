# frozen_string_literal: true

module FlipperTrail
  class Configuration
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
