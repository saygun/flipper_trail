# frozen_string_literal: true

require 'flipper_trail/adapter'

RSpec.describe FlipperTrail::Adapter do
  let(:storage) { FlipperTrail::Test::MemoryStorage.new }
  let(:flipper) { Flipper.new(described_class.new(Flipper::Adapters::Memory.new)) }

  before { FlipperTrail.configure { |c| c.storage = storage } }

  it 'records an enable as a changed entry' do
    flipper.enable(:search)
    enable_entry = storage.entries.find { |e| e.operation == :enable }
    expect(enable_entry.gate_name).to eq('boolean')
  end

  it "records a 'create' entry for a brand-new feature" do
    flipper.enable(:search)
    add_entry = storage.entries.find { |e| e.operation == :add }
    expect(add_entry.before).to be_nil
  end

  it 'captures distinct before and after state on enable' do
    flipper.enable(:search)
    enable_entry = storage.entries.find { |e| e.operation == :enable }
    expect(enable_entry.before).not_to eq(enable_entry.after)
  end

  it 'suppresses no-op writes when enabling an already-enabled feature' do
    flipper.enable(:search)
    count_after_first = storage.entries.size
    flipper.enable(:search)
    expect(storage.entries.size).to eq(count_after_first)
  end

  it 'records a disable' do
    flipper.enable(:search)
    flipper.disable(:search)
    expect(storage.entries.map(&:operation)).to include(:disable)
  end

  it 'passes reads straight through to the wrapped adapter' do
    flipper.enable(:search)
    expect(flipper.enabled?(:search)).to be(true)
  end

  it 'records a remove with a nil after-state' do
    flipper.enable(:search)
    flipper.remove(:search)
    remove_entry = storage.entries.find { |e| e.operation == :remove }
    expect(remove_entry.after).to be_nil
  end

  it 'records a clear with a real before/after diff' do
    flipper.enable_percentage_of_actors(:search, 25)
    flipper.feature(:search).clear
    clear_entry = storage.entries.find { |e| e.operation == :clear }
    expect(clear_entry.before).not_to eq(clear_entry.after)
  end

  it 'forwards get_all keyword arguments without raising' do
    decorator = described_class.new(Flipper::Adapters::Memory.new)
    expect { decorator.get_all(cache_bust: true) }.not_to raise_error
  end

  it 'wraps an adapter for auditing via FlipperTrail.wrap' do
    expect(FlipperTrail.wrap(Flipper::Adapters::Memory.new)).to be_a(described_class)
  end

  it 'audits writes made through a FlipperTrail.wrap-ed adapter' do
    Flipper.new(FlipperTrail.wrap(Flipper::Adapters::Memory.new)).enable(:wrapped)
    expect(storage.entries.map(&:feature_name)).to include('wrapped')
  end
end
