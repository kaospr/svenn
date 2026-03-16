require "test_helper"

class HomeworkPolicyTest < ActiveSupport::TestCase
  setup do
    @alice = users(:alice)
    @bob = users(:bob)
    @homework = homeworks(:pending_homework)
  end

  test "owner can show their homework" do
    assert HomeworkPolicy.new(@alice, @homework).show?
  end

  test "non-owner cannot show another user's homework" do
    assert_not HomeworkPolicy.new(@bob, @homework).show?
  end

  test "owner can update their homework" do
    assert HomeworkPolicy.new(@alice, @homework).update?
  end

  test "non-owner cannot update another user's homework" do
    assert_not HomeworkPolicy.new(@bob, @homework).update?
  end

  test "owner can destroy their homework" do
    assert HomeworkPolicy.new(@alice, @homework).destroy?
  end

  test "non-owner cannot destroy another user's homework" do
    assert_not HomeworkPolicy.new(@bob, @homework).destroy?
  end

  test "any user can index homeworks" do
    assert HomeworkPolicy.new(@alice, Homework).index?
    assert HomeworkPolicy.new(@bob, Homework).index?
  end

  test "any user can create homeworks" do
    assert HomeworkPolicy.new(@alice, Homework.new).create?
    assert HomeworkPolicy.new(@bob, Homework.new).create?
  end
end
