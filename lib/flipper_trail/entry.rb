# frozen_string_literal: true

module FlipperTrail
  # An immutable record of a single feature-flag change: which feature and gate,
  # the operation, the before/after state, the {Actor}, and when it happened.
  #
  # @!attribute [rw] feature_name
  #   @return [String] the feature key
  # @!attribute [rw] operation
  #   @return [Symbol] the write performed (`:add`, `:remove`, `:clear`,
  #     `:enable`, `:disable`)
  # @!attribute [rw] gate_name
  #   @return [String, nil] the gate affected, if any
  # @!attribute [rw] before
  #   @return [Object] the gate state before the change
  # @!attribute [rw] after
  #   @return [Object] the gate state after the change
  # @!attribute [rw] actor
  #   @return [Actor, nil] who made the change
  # @!attribute [rw] created_at
  #   @return [Time] when the change was recorded
  Entry = Struct.new(
    :feature_name, :operation, :gate_name, :before, :after, :actor, :created_at,
    keyword_init: true
  ) do
    # @return [Boolean] whether the change altered the feature's state
    def changed?
      before != after
    end
  end
end
