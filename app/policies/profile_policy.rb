class ProfilePolicy < ApplicationPolicy
  def show?
    owner?
  end

  def update?
    owner?
  end

  private

  def owner?
    record == user
  end
end
