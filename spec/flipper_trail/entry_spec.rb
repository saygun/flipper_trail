# frozen_string_literal: true

require "flipper_trail/entry"

RSpec.describe FlipperTrail::Entry do
  subject(:entry) do
    described_class.new(
      feature_name: "search",
      operation: :enable,
      gate_name: "boolean",
      before: { "boolean" => nil },
      after: { "boolean" => "true" },
      actor: nil,
      created_at: Time.at(0)
    )
  end

  it "exposes the feature name" do
    expect(entry.feature_name).to eq("search")
  end

  it "exposes the operation" do
    expect(entry.operation).to eq(:enable)
  end

  it "reports a change when before and after differ" do
    expect(entry).to be_changed
  end
end
