require "test_helper"

class HomePolicyTest < ActiveSupport::TestCase
  test "any user can see home" do
    assert HomePolicy.new(users(:alice), :home).show?
  end

  test "another user can also see home" do
    assert HomePolicy.new(users(:bob), :home).show?
  end
end
