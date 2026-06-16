# frozen_string_literal: true

RSpec.describe FlipperTrail::Recorder do
  subject(:recorder) { described_class.new }

  let(:storage) { FlipperTrail::Test::MemoryStorage.new }

  before { FlipperTrail.configure { |c| c.storage = storage } }
  after { FlipperTrail::Current.reset }

  def record(before:, after:, feature: 'search', operation: :enable, gate_name: 'boolean')
    recorder.record(feature_name: feature, operation: operation,
                    gate_name: gate_name, before: before, after: after)
  end

  it 'persists a changed entry' do
    record(before: { 'boolean' => nil }, after: { 'boolean' => 'true' })
    expect(storage.entries.size).to eq(1)
  end

  it 'suppresses a no-op diff' do
    record(before: { 'boolean' => 'true' }, after: { 'boolean' => 'true' })
    expect(storage.entries).to be_empty
  end

  it 'skips ignored features' do
    FlipperTrail.configuration.ignored_features = ['search']
    record(before: nil, after: { 'boolean' => 'true' })
    expect(storage.entries).to be_empty
  end

  it 'attributes the entry to Current.actor' do
    FlipperTrail::Current.actor = FlipperTrail::Actor.new(type: 'user', id: '42', label: 'a@x.com')
    record(before: nil, after: { 'boolean' => 'true' })
    expect(storage.entries.first.actor.label).to eq('a@x.com')
  end

  it 'falls back to the system actor when no actor is present' do
    record(before: nil, after: { 'boolean' => 'true' })
    expect(storage.entries.first.actor.type).to eq('system')
  end

  it 'routes storage errors to on_error instead of raising' do
    errors = []
    FlipperTrail.configuration.on_error = ->(e, _entry) { errors << e }
    allow(storage).to receive(:record).and_raise(StandardError, 'db down')
    record(before: nil, after: { 'boolean' => 'true' })
    expect(errors.size).to eq(1)
  end

  it 're-raises storage errors when raise_on_audit_error is true' do
    FlipperTrail.configuration.raise_on_audit_error = true
    allow(storage).to receive(:record).and_raise(StandardError, 'db down')
    expect { record(before: nil, after: { 'boolean' => 'true' }) }.to raise_error(StandardError)
  end
end
