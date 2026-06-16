# frozen_string_literal: true

require 'flipper_trail/current'

module FlipperTrail
  # Rack middleware that resolves the current actor for the duration of a request
  # and stores it on {Current}, so flag changes during that request are attributed
  # to it.
  #
  # @example Insert into a Rails app
  #   config.middleware.use FlipperTrail::Middleware, resolver: ->(env) { env["warden"].user }
  class Middleware
    # @param app [#call] the next Rack app in the stack
    # @param resolver [#call, nil] resolves the request's actor; may take the
    #   Rack env (called with it) or take no arguments (called zero-arity). When
    #   nil, falls back to the configured `actor_resolver`.
    def initialize(app, resolver: nil)
      @app = app
      @resolver = resolver
    end

    # Sets the resolved actor on {Current} for the wrapped request.
    #
    # @param env [Hash] the Rack environment
    # @return [Array(Integer, Hash, #each)] the Rack response
    def call(env)
      Current.set(actor: resolve(env)) { @app.call(env) }
    end

    private

    # The injected `resolver:` MAY take env (it runs inside a request). The shared
    # config.actor_resolver is ALWAYS called zero-arity — it's the same fallback the Recorder
    # uses off-request (console/job), so keeping one contract avoids an arity-mismatch crash there.
    def resolve(env)
      if @resolver
        @resolver.arity.zero? ? @resolver.call : @resolver.call(env)
      else
        FlipperTrail.configuration.actor_resolver&.call
      end
    end
  end
end
