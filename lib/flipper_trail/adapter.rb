# frozen_string_literal: true

require 'set'
require 'flipper'

module FlipperTrail
  # A Flipper adapter decorator that captures the before/after state of every
  # write (add, remove, clear, enable, disable) and records it as an audit entry.
  # Reads and bulk operations pass straight through unaudited.
  #
  # @example Wrap your Flipper adapter
  #   Flipper.configure do |config|
  #     config.adapter { FlipperTrail::Adapter.new(Flipper::Adapters::ActiveRecord.new) }
  #   end
  class Adapter
    include ::Flipper::Adapter

    # @param adapter [Flipper::Adapter] the underlying adapter to decorate
    # @param recorder [Recorder, nil] the recorder to use; defaults to
    #   {FlipperTrail.recorder} when nil
    def initialize(adapter, recorder: nil)
      @adapter = adapter
      @recorder = recorder
      FlipperTrail.configuration.infer_storage_from(adapter)
    end

    # Public reader so Flipper::Adapter#adapter_stack recurses into us (matches Flipper's own Wrapper/Memoizable).
    attr_reader :adapter

    def name
      @adapter.name
    end

    # --- reads / bulk ops: pass straight through (not audited) ---
    # NOTE: get_all/export take kwargs in Flipper 1.x (Synchronizer/Memoizable/Cache call get_all(**kwargs));
    # the override MUST keep that arity or it raises ArgumentError on import/sync/cloud paths.
    def features = @adapter.features
    def get(feature) = @adapter.get(feature)
    def get_multi(features) = @adapter.get_multi(features)
    def get_all(**kwargs) = @adapter.get_all(**kwargs)
    def read_only? = @adapter.read_only?
    def import(source) = @adapter.import(source)
    def export(*args, **kwargs) = @adapter.export(*args, **kwargs)

    # --- writes: capture before/after ---
    def add(feature)
      existed = @adapter.features.include?(feature.key)
      before = existed ? snapshot(feature) : nil
      result = @adapter.add(feature)
      record(feature, :add, nil, before, snapshot(feature))
      result
    end

    def remove(feature)
      before = snapshot(feature)
      result = @adapter.remove(feature)
      record(feature, :remove, nil, before, nil)
      result
    end

    def clear(feature)
      before = snapshot(feature)
      result = @adapter.clear(feature)
      record(feature, :clear, nil, before, snapshot(feature))
      result
    end

    def enable(feature, gate, thing)
      before = snapshot(feature)
      result = @adapter.enable(feature, gate, thing)
      record(feature, :enable, gate.name, before, snapshot(feature))
      result
    end

    def disable(feature, gate, thing)
      before = snapshot(feature)
      result = @adapter.disable(feature, gate, thing)
      record(feature, :disable, gate.name, before, snapshot(feature))
      result
    end

    private

    def snapshot(feature)
      normalize(@adapter.get(feature))
    end

    def normalize(gate_values)
      gate_values.each_with_object({}) do |(key, value), memo|
        memo[key.to_s] = value.is_a?(Set) ? value.to_a.map(&:to_s).sort : value
      end
    end

    def record(feature, operation, gate_name, before, after)
      recorder.record(
        feature_name: feature.key,
        operation: operation,
        gate_name: gate_name,
        before: before,
        after: after
      )
    end

    def recorder
      @recorder || FlipperTrail.recorder
    end
  end
end
