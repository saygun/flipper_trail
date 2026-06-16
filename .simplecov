# frozen_string_literal: true

SimpleCov.configure do
  enable_coverage :branch

  add_filter '/spec/'
  # Loaded only under MONGOID=1 (see spec/support/mongoid_helper.rb); in the
  # default run it is never required, so it would read as 0% uncovered.
  add_filter %r{/storage/mongoid}

  # Default run measures 95.02% line coverage; gate just below so `rake` is green.
  minimum_coverage line: 95
end
