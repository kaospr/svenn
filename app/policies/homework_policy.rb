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

  def start?
    owner?
  end

  def complete?
    owner?
  end

  def skip?
    owner?
  end

  def submit?
    owner?
  end

  def results?
    owner?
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
