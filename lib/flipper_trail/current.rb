# frozen_string_literal: true

# `require "active_support"` is REQUIRED before current_attributes: on ActiveSupport 7.2/8.0,
# requiring only "active_support/current_attributes" leaves ActiveSupport::CodeGenerator (load time)
# and ActiveSupport::IsolatedExecutionState (runtime) unresolved, so `attribute :actor` raises NameError.
require 'active_support'
require 'active_support/current_attributes'

module FlipperTrail
  class Current < ActiveSupport::CurrentAttributes
    attribute :actor
  end
end
