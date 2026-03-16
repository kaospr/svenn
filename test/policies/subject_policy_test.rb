require "test_helper"

class SubjectPolicyTest < ActiveSupport::TestCase
  setup do
    @alice = users(:alice)
    @bob = users(:bob)
    @subject = subjects(:ruby_basics)
  end

  test "any user can index subjects" do
    assert SubjectPolicy.new(@alice, Subject).index?
    assert SubjectPolicy.new(@bob, Subject).index?
  end

  test "any user can create subjects" do
    assert SubjectPolicy.new(@alice, Subject.new).create?
    assert SubjectPolicy.new(@bob, Subject.new).create?
  end

  test "owner can show their subject" do
    assert SubjectPolicy.new(@alice, @subject).show?
  end

  test "non-owner cannot show another user's subject" do
    assert_not SubjectPolicy.new(@bob, @subject).show?
  end

  test "owner can update their subject" do
    assert SubjectPolicy.new(@alice, @subject).update?
  end

  test "non-owner cannot update another user's subject" do
    assert_not SubjectPolicy.new(@bob, @subject).update?
  end

  test "owner can destroy their subject" do
    assert SubjectPolicy.new(@alice, @subject).destroy?
  end

  test "non-owner cannot destroy another user's subject" do
    assert_not SubjectPolicy.new(@bob, @subject).destroy?
  end

  test "edit delegates to update" do
    assert SubjectPolicy.new(@alice, @subject).edit?
    assert_not SubjectPolicy.new(@bob, @subject).edit?
  end

  test "new delegates to create" do
    assert SubjectPolicy.new(@alice, Subject.new).new?
  end
end
