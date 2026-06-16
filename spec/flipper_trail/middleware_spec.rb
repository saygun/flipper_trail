# frozen_string_literal: true

require 'flipper_trail/middleware'

RSpec.describe FlipperTrail::Middleware do
  let(:captured) { [] }
  let(:downstream) do
    lambda { |_env|
      captured << FlipperTrail::Current.actor
      [200, {}, ['ok']]
    }
  end

  it 'sets Current.actor for the downstream app using an explicit resolver' do
    middleware = described_class.new(downstream, resolver: ->(_env) { 'alice' })
    middleware.call({})
    expect(captured.first).to eq('alice')
  end

  it 'resets Current.actor after the request' do
    middleware = described_class.new(downstream, resolver: ->(_env) { 'alice' })
    middleware.call({})
    expect(FlipperTrail::Current.actor).to be_nil
  end

  it 'falls back to the configured actor_resolver' do
    FlipperTrail.configure { |c| c.actor_resolver = -> { 'from-config' } }
    middleware = described_class.new(downstream)
    middleware.call({})
    expect(captured.first).to eq('from-config')
  end
end
