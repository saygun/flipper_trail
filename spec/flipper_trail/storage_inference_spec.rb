# frozen_string_literal: true

RSpec.describe 'FlipperTrail storage inference' do # rubocop:disable RSpec/DescribeClass
  # spec_helper resets the global config (storage :auto) before each example.

  it 'infers the ActiveRecord audit store from an ActiveRecord Flipper adapter' do
    stub_const('Flipper::Adapters::ActiveRecord', Class.new)
    FlipperTrail::Adapter.new(Flipper::Adapters::ActiveRecord.new)
    expect(FlipperTrail.configuration.storage_backend).to be_a(FlipperTrail::Storage::ActiveRecord)
  end

  it 'lets an explicit storage override inference' do
    stub_const('Flipper::Adapters::Mongo', Class.new)
    memory = FlipperTrail::Test::MemoryStorage.new
    FlipperTrail.configure { |c| c.storage = memory }
    FlipperTrail::Adapter.new(Flipper::Adapters::Mongo.new) # would infer :mongoid, but explicit wins
    expect(FlipperTrail.configuration.storage_backend).to be(memory)
  end

  it "raises a clear error when the wrapped adapter can't be inferred and storage is unset" do
    FlipperTrail::Adapter.new(Flipper::Adapters::Memory.new) # Memory not in the inference map; storage is :auto
    expect { FlipperTrail.configuration.storage_backend }
      .to raise_error(ArgumentError, /could not infer an audit store/i)
  end

  it 'falls back to ActiveRecord when no adapter has been wrapped' do
    expect(FlipperTrail.configuration.storage_backend).to be_a(FlipperTrail::Storage::ActiveRecord)
  end
end

if ENV['MONGOID']
  RSpec.describe 'FlipperTrail storage inference (Mongoid)' do
    it 'infers the Mongoid audit store from a Mongo Flipper adapter' do
      stub_const('Flipper::Adapters::Mongo', Class.new)
      FlipperTrail::Adapter.new(Flipper::Adapters::Mongo.new)
      expect(FlipperTrail.configuration.storage_backend).to be_a(FlipperTrail::Storage::Mongoid)
    end
  end
end
