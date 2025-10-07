module Tenant
  class SpaceOwnershipPolicy < BasePolicy
    def edit?
      update?
    end

    def update?
      space_user.owner_role?
    end
  end
end
