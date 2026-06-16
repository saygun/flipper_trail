# frozen_string_literal: true

require 'rails/railtie'

module FlipperTrail
  class Railtie < ::Rails::Railtie
    generators do
      require 'flipper_trail/generators/flipper_trail/install_generator'
    end
  end
end
