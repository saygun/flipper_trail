# frozen_string_literal: true

RSpec.describe 'FlipperTrail end-to-end' do # rubocop:disable RSpec/DescribeClass
  let(:storage) { FlipperTrail::Test::MemoryStorage.new }
  let(:flipper) { Flipper.new(FlipperTrail::Adapter.new(Flipper::Adapters::Memory.new)) }

  before do
    FlipperTrail.configure { |c| c.storage = storage }
    FlipperTrail::Current.actor =
      FlipperTrail::Actor.new(type: 'user', id: '42', label: 'a@x.com')
  end

  after { FlipperTrail::Current.reset }

  it 'returns history for a feature, newest first' do
    flipper.enable(:search)
    flipper.disable(:search)
    expect(FlipperTrail.history(feature: 'search').first.operation).to eq(:disable)
  end

  it 'filters history by actor id' do
    flipper.enable(:search)
    expect(FlipperTrail.history(actor_id: '42')).not_to be_empty
  end

  it 'records who made the change' do
    flipper.enable(:search)
    expect(FlipperTrail.history(feature: 'search').last.actor.label).to eq('a@x.com')
  end

  it 'attributes to the system actor when no Current.actor is set' do
    FlipperTrail::Current.reset
    flipper.enable(:search)
    expect(FlipperTrail.history(feature: 'search').first.actor.type).to eq('system')
  end

  it 'skips ignored features end-to-end' do
    FlipperTrail.configuration.ignored_features = ['secret']
    flipper.enable(:secret)
    expect(FlipperTrail.history(feature: 'secret')).to be_empty
  end
end
