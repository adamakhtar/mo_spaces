class SpacePolicy < ApplicationPolicy
  attr_reader :space_user, :space

  def initialize(space_user, space)
    @space_user = space_user
    @space = space
  end

  def index?
    true
  end

  def create?
    true
  end
end
