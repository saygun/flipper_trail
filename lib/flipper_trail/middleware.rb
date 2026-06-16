# frozen_string_literal: true

require 'flipper_trail/current'

module FlipperTrail
  class Middleware
    def initialize(app, resolver: nil)
      @app = app
      @resolver = resolver
    end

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
