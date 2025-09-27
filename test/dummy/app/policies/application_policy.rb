# frozen_string_literal: true

class ApplicationPolicy
  attr_reader :actor, :record

  def initialize(actor, record)
    @actor = actor
    @record = record
  end

  def index?
    false
  end

  def show?
    false
  end

  def create?
    false
  end

  def new?
    create?
  end

  def update?
    false
  end

  def edit?
    update?
  end

  def destroy?
    false
  end

  class Scope
    def initialize(actor, scope)
      @actor = actor
      @scope = scope
    end

    def resolve
      raise NoMethodError, "You must define #resolve in #{self.class}"
    end

    private

    attr_reader :actor, :scope
  end
end
