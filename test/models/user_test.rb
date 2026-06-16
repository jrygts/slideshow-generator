# frozen_string_literal: true

require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "tracks monthly generation quota" do
    user = users(:one)
    user.update!(generations_this_month: 0, last_generation_reset: Date.current)

    assert user.can_generate_with_shared_key?
    user.record_generation!
    assert_equal 1, user.reload.generations_this_month
  end

  test "resets quota on new month" do
    user = users(:one)
    user.update!(generations_this_month: 5, last_generation_reset: 1.month.ago.to_date)

    user.reset_generation_quota_if_needed!
    assert_equal 0, user.generations_this_month
  end
end