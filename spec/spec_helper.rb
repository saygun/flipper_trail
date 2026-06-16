# frozen_string_literal: true

require 'simplecov'
SimpleCov.start

require 'flipper'
require 'flipper_trail'

Dir[File.expand_path('support/**/*.rb', __dir__)].each { |f| require f }

RSpec.configure do |config|
  config.expect_with(:rspec) { |c| c.syntax = :expect }
  config.disable_monkey_patching!
  config.order = :random

  config.before do
    FlipperTrail.reset! if FlipperTrail.respond_to?(:reset!)
  end
end
