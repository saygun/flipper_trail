# frozen_string_literal: true

require 'mongoid'
require 'flipper_trail/entry'
require 'flipper_trail/actor'

module FlipperTrail
  module Storage
    class Mongoid
      class Entry
        include ::Mongoid::Document

        store_in collection: 'flipper_trail_entries'

        field :feature_name, type: String
        field :operation, type: String
        field :gate_name, type: String
        field :before_state, type: Hash
        field :after_state, type: Hash
        field :actor_type, type: String
        field :actor_id, type: String
        field :actor_label, type: String
        field :created_at, type: Time

        index({ feature_name: 1, created_at: -1 })
        index({ created_at: -1 })
        index({ actor_id: 1, created_at: -1 })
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
        scope = scope.gte(created_at: since) if since
        scope = scope.lte(created_at: until_time) if until_time
        # _id DESC is a deterministic tiebreaker (BSON ObjectId is creation-ordered)
        # so equal-timestamp bursts stay newest-first.
        scope.order_by(created_at: :desc, _id: :desc).limit(limit).map { |doc| to_entry(doc) }
      end

      private

      def to_entry(doc)
        FlipperTrail::Entry.new(
          feature_name: doc.feature_name,
          operation: doc.operation.to_sym,
          gate_name: doc.gate_name,
          before: doc.before_state,
          after: doc.after_state,
          actor: FlipperTrail::Actor.new(type: doc.actor_type, id: doc.actor_id, label: doc.actor_label),
          created_at: doc.created_at
        ).freeze
      end
    end
  end
end
