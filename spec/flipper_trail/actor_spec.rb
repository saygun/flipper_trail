# frozen_string_literal: true

require "flipper_trail/actor"

RSpec.describe FlipperTrail::Actor do
  # Local Struct via `let` — do NOT assign a top-level constant inside the describe block;
  # it leaks into Object (::FakeUser) and is visible to every other spec file.
  let(:fake_user_class) { Struct.new(:id, :email) }
  let(:fake_user) { fake_user_class.new(42, "a@x.com") }

  it "returns the same actor unchanged when given an Actor" do
    actor = described_class.new(type: "user", id: "1", label: "a@x.com")
    expect(described_class.wrap(actor)).to be(actor)
  end

  it "returns nil for nil" do
    expect(described_class.wrap(nil)).to be_nil
  end

  it "builds an actor from a hash" do
    expect(described_class.wrap(type: "system", id: nil, label: "system").label).to eq("system")
  end

  it "derives id from a model responding to #id" do
    expect(described_class.wrap(fake_user).id).to eq("42")
  end

  it "derives label from a model responding to #email" do
    expect(described_class.wrap(fake_user).label).to eq("a@x.com")
  end
end
