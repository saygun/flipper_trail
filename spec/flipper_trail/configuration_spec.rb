# frozen_string_literal: true

RSpec.describe FlipperTrail::Configuration do
  it 'defaults storage to :active_record' do
    expect(described_class.new.storage).to eq(:active_record)
  end

  it 'defaults the system actor to a system hash' do
    expect(described_class.new.system_actor[:type]).to eq('system')
  end

  it 'returns a custom storage object that responds to #record' do
    backend = Object.new.tap { |o| def o.record(_entry); end }
    config = described_class.new
    config.storage = backend
    expect(config.storage_backend).to be(backend)
  end

  it 'raises for an unknown storage symbol' do
    config = described_class.new
    config.storage = :redis
    expect { config.storage_backend }.to raise_error(ArgumentError, /Unknown FlipperTrail storage/)
  end
end
