module Tenant
  class SpaceUserPolicy < BasePolicy
    def index?
      space_user.alive_role?
    end

    def edit?
      update?
    end

    def update?
      space_user.owner_role? || space_user.admin_role?
    end
  end
end
