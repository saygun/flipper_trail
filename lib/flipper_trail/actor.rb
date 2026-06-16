# frozen_string_literal: true

module FlipperTrail
  # The party a flag change is attributed to, normalized to a `type`, `id`, and
  # `label`. Build one with {wrap}.
  class Actor
    # @!attribute [r] type
    #   @return [String, nil] the actor type (e.g. `"user"`, `"system"`)
    # @!attribute [r] id
    #   @return [String, nil] the actor id, coerced to a string
    # @!attribute [r] label
    #   @return [String, nil] a human-readable label (email, name, or to_s)
    attr_reader :type, :id, :label

    def initialize(type:, id:, label:)
      @type = type
      @id = id&.to_s
      @label = label
    end

    # Coerces an arbitrary object into an {Actor}.
    #
    # @param object [Actor, Hash, Object, nil] an Actor (returned as-is), a Hash
    #   with `:type`/`:id`/`:label`, a model (deriving id and label), or nil
    # @return [Actor, nil] the wrapped actor, or nil when given nil
    def self.wrap(object)
      case object
      when nil then nil
      when Actor then object
      when Hash then new(type: object[:type] || object['type'],
                         id: object[:id] || object['id'],
                         label: object[:label] || object['label'])
      else from_model(object)
      end
    end

    def self.from_model(object)
      id = object.respond_to?(:id) ? object.id : object.to_s
      label =
        if object.respond_to?(:email) then object.email
        elsif object.respond_to?(:name) then object.name
        else object.to_s
        end
      new(type: 'user', id: id, label: label)
    end

    def to_h
      { type: type, id: id, label: label }
    end
  end
end
