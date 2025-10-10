module Tenant
  class SpaceInvitationPolicy < BasePolicy
    def index?
      space_user.owner_role?
    end

    def edit?
      update?
    end

    def update?
      space_user.owner_role?
    end

    def destroy?
      space_user.owner_role?
    end
  end
end
