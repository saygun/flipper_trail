# frozen_string_literal: true

module FlipperTrail
  Entry = Struct.new(
    :feature_name, :operation, :gate_name, :before, :after, :actor, :created_at,
    keyword_init: true
  ) do
    def changed?
      before != after
    end
  end
end
