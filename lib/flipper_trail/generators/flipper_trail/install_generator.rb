# frozen_string_literal: true

require "rails/generators"
require "rails/generators/migration"
require "active_record"

module FlipperTrail
  module Generators
    class InstallGenerator < ::Rails::Generators::Base
      include ::Rails::Generators::Migration

      source_root File.expand_path("templates", __dir__)

      def self.next_migration_number(dirname)
        next_number = current_migration_number(dirname) + 1
        ::ActiveRecord::Migration.next_migration_number(next_number)
      end

      def create_initializer
        template "initializer.rb.tt", "config/initializers/flipper_trail.rb"
      end

      # NOTE: must NOT be named `create_migration` — Rails::Generators::Migration already defines an
      # instance method `create_migration(destination, data, config)` that migration_template calls internally;
      # a zero-arg Thor command of the same name shadows it and raises ArgumentError (given 3, expected 0).
      def create_migration_file
        migration_template "migration.rb.tt", "db/migrate/create_flipper_trail_entries.rb"
      end
    end
  end
end
