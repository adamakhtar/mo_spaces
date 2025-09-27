module Tenant
  class BasePolicy < ApplicationPolicy
    alias_method :space_user, :actor

    def initialize(actor, record)
      enforce_authenticated!(actor)
      enforce_actor_is_space_user!(actor)

      super(actor, record)
    end

    private

    def enforce_authenticated!(actor)
      return unless actor.nil?

      raise Pundit::NotAuthorizedError, "must be logged in"
    end

    def enforce_actor_is_space_user!(actor)
      return if actor.is_a?(SpaceUser)
      raise ArgumentError, "Expected SpaceUser instance but got #{actor.class.name}"
    end
  end
end