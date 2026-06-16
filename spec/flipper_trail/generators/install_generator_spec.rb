# frozen_string_literal: true

require "tmpdir"
require "fileutils"
require "rails/generators"
require "flipper_trail/generators/flipper_trail/install_generator"

RSpec.describe FlipperTrail::Generators::InstallGenerator do
  around do |example|
    Dir.mktmpdir do |dir|
      @dir = dir
      example.run
    end
  end

  it "creates the initializer" do
    described_class.start([], destination_root: @dir)
    expect(File).to exist(File.join(@dir, "config/initializers/flipper_trail.rb"))
  end

  it "creates the migration" do
    described_class.start([], destination_root: @dir)
    expect(Dir[File.join(@dir, "db/migrate/*_create_flipper_trail_entries.rb")]).not_to be_empty
  end
end
