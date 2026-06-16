# frozen_string_literal: true

require "test_helper"

class Slidesmith::SlideDataTest < ActiveSupport::TestCase
  test "normalizes slide with defaults" do
    slide = Slidesmith::SlideData.normalize_slide({ "title" => "Test" }, order: 1)

    assert_equal "Test", slide["title"]
    assert_equal "dark_gradient", slide["visual_preset"]
    assert slide["id"].present?
  end
end