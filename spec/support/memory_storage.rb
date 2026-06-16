# frozen_string_literal: true

module FlipperTrail
  module Test
    class MemoryStorage
      attr_reader :entries

      def initialize
        @entries = []
      end

      def record(entry)
        @entries << entry
        entry
      end

      def query(feature: nil, actor_id: nil, since: nil, until_time: nil, limit: 100)
        result = @entries
        result = result.select { |e| e.feature_name == feature.to_s } if feature
        result = result.select { |e| e.actor&.id == actor_id.to_s } if actor_id
        result = result.select { |e| e.created_at >= since } if since
        result = result.select { |e| e.created_at <= until_time } if until_time
        result.sort_by(&:created_at).reverse.first(limit)
      end
    end
  end
end
