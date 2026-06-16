# frozen_string_literal: true

require 'flipper_trail/current'

RSpec.describe FlipperTrail::Current do
  after { described_class.reset }

  it 'stores and returns the actor' do
    described_class.actor = 'alice'
    expect(described_class.actor).to eq('alice')
  end

  it 'clears the actor on reset' do
    described_class.actor = 'alice'
    described_class.reset
    expect(described_class.actor).to be_nil
  end
end
