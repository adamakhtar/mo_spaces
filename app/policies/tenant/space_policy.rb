module Tenant
  class SpacePolicy < BasePolicy
    def show?
      space_user.alive_role?
    end

    def update?
      space_user.owner_role?
    end
  end
end
