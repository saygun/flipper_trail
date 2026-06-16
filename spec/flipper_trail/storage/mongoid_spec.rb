# frozen_string_literal: true

if ENV["MONGOID"]
  require "flipper_trail/storage/mongoid"

  RSpec.describe FlipperTrail::Storage::Mongoid do
    subject(:backend) { described_class.new }

    let(:entry) do
      FlipperTrail::Entry.new(
        feature_name: "search", operation: :enable, gate_name: "boolean",
        before: { "boolean" => nil }, after: { "boolean" => "true" },
        actor: FlipperTrail::Actor.new(type: "user", id: "42", label: "a@x.com"),
        created_at: Time.now
      )
    end

    before { described_class::Entry.delete_all }

    it "persists an entry" do
      backend.record(entry)
      expect(described_class::Entry.count).to eq(1)
    end

    it "round-trips the feature name through query" do
      backend.record(entry)
      expect(backend.query(feature: "search").first.feature_name).to eq("search")
    end

    it "round-trips the before/after state" do
      backend.record(entry)
      expect(backend.query(feature: "search").first.after).to eq("boolean" => "true")
    end

    it "filters by actor id" do
      backend.record(entry)
      expect(backend.query(actor_id: "42").size).to eq(1)
    end

    it "returns newest first" do
      backend.record(entry)
      backend.record(FlipperTrail::Entry.new(**entry.to_h, operation: :disable, created_at: Time.now + 1))
      expect(backend.query(feature: "search").first.operation).to eq(:disable)
    end
  end
end
