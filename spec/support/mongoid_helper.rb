# frozen_string_literal: true

if ENV['MONGOID']
  require 'mongoid'

  Mongoid.configure do |config|
    config.clients.default = {
      hosts: ['127.0.0.1:27017'],
      database: 'flipper_trail_test'
    }
  end
end
