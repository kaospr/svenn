require "test_helper"

class ProfilePolicyTest < ActiveSupport::TestCase
  setup do
    @alice = users(:alice)
    @bob = users(:bob)
  end

  test "user can show own profile" do
    assert ProfilePolicy.new(@alice, @alice).show?
  end

  test "user cannot show another user's profile" do
    assert_not ProfilePolicy.new(@alice, @bob).show?
  end

  test "user can update own profile" do
    assert ProfilePolicy.new(@alice, @alice).update?
  end

  test "user cannot update another user's profile" do
    assert_not ProfilePolicy.new(@alice, @bob).update?
  end

  test "edit delegates to update" do
    assert ProfilePolicy.new(@alice, @alice).edit?
    assert_not ProfilePolicy.new(@alice, @bob).edit?
  end
end
