# frozen_string_literal: true

require "test_helper"

class SlideshowTest < ActiveSupport::TestCase
  test "normalizes slides on save" do
    slideshow = slideshows(:one)
    slideshow.slides_json = [
      { title: "Hook", bullets: ["Point one"], visual_preset: "dark_gradient" }
    ]
    slideshow.save!

    slide = slideshow.slides.first
    assert slide["id"].present?
    assert_equal "Hook", slide["title"]
    assert_equal ["Point one"], slide["bullets"]
  end
end