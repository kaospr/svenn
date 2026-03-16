class HomeworkPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    owner?
  end

  def create?
    true
  end

  def update?
    owner?
  end

  def destroy?
    owner?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.joins(:subject).where(subjects: { user: user })
    end
  end

  private

  def owner?
    record.subject.user == user
  end
end
