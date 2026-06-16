# frozen_string_literal: true

require 'active_record'

module FlipperTrail
  module Test
    def self.setup_active_record!
      # Guard BEFORE establish_connection: a :memory: DB lives only as long as its connection, and
      # re-establishing hands out a fresh empty DB (the guard must protect the connection, not just the table).
      return if ActiveRecord::Base.connected? &&
                ActiveRecord::Base.connection.table_exists?(:flipper_trail_entries)

      ActiveRecord::Base.establish_connection(adapter: 'sqlite3', database: ':memory:')
      ActiveRecord::Base.connection.create_table :flipper_trail_entries do |t|
        t.string :feature_name, null: false
        t.string :operation, null: false
        t.string :gate_name
        t.json :before_state
        t.json :after_state
        t.string :actor_type
        t.string :actor_id
        t.string :actor_label
        t.datetime :created_at, null: false

        t.index %i[feature_name created_at]
        t.index :created_at
        t.index %i[actor_id created_at]
      end
    end
  end
end
