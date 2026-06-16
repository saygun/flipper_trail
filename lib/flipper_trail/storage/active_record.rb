# frozen_string_literal: true

require "active_record"
require "flipper_trail/entry"
require "flipper_trail/actor"

module FlipperTrail
  module Storage
    class ActiveRecord
      class Entry < ::ActiveRecord::Base
        self.table_name = "flipper_trail_entries"
      end

      def record(entry)
        Entry.create!(
          feature_name: entry.feature_name,
          operation: entry.operation.to_s,
          gate_name: entry.gate_name,
          before_state: entry.before,
          after_state: entry.after,
          actor_type: entry.actor&.type,
          actor_id: entry.actor&.id,
          actor_label: entry.actor&.label,
          created_at: entry.created_at
        )
      end

      def query(feature: nil, actor_id: nil, since: nil, until_time: nil, limit: 100)
        scope = Entry.all
        scope = scope.where(feature_name: feature.to_s) if feature
        scope = scope.where(actor_id: actor_id.to_s) if actor_id
        scope = scope.where(arel_table[:created_at].gteq(since)) if since
        scope = scope.where(arel_table[:created_at].lteq(until_time)) if until_time
        # id DESC is a deterministic tiebreaker so bursts with equal created_at stay newest-first.
        scope.order(created_at: :desc, id: :desc).limit(limit).map { |row| to_entry(row) }
      end

      private

      def arel_table
        Entry.arel_table
      end

      def to_entry(row)
        FlipperTrail::Entry.new(
          feature_name: row.feature_name,
          operation: row.operation.to_sym,
          gate_name: row.gate_name,
          before: row.before_state,
          after: row.after_state,
          actor: FlipperTrail::Actor.new(type: row.actor_type, id: row.actor_id, label: row.actor_label),
          created_at: row.created_at
        ).freeze
      end
    end
  end
end
