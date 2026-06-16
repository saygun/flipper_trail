# frozen_string_literal: true

module FlipperTrail
  class Actor
    attr_reader :type, :id, :label

    def initialize(type:, id:, label:)
      @type = type
      @id = id&.to_s
      @label = label
    end

    def self.wrap(object)
      case object
      when nil then nil
      when Actor then object
      when Hash then new(type: object[:type] || object["type"],
                         id: object[:id] || object["id"],
                         label: object[:label] || object["label"])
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
      new(type: "user", id: id, label: label)
    end

    def to_h
      { type: type, id: id, label: label }
    end
  end
end
