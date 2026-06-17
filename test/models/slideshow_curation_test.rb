# frozen_string_literal: true

require "test_helper"

class SlideshowCurationTest < ActiveSupport::TestCase
  test "defaults curation_status to generated" do
    slideshow = slideshows(:one)

    assert_equal "generated", slideshow.curation_status
  end

  test "keep! and discard! update curation_status" do
    slideshow = slideshows(:variant_ready)

    slideshow.keep!
    assert slideshow.kept?

    slideshow.discard!
    assert slideshow.discarded?
  end

  test "hook_text prefers hook column then first slide title" do
    slideshow = slideshows(:variant_ready)
    assert_equal "Wake up earlier", slideshow.hook_text

    slideshow.update!(hook: nil)
    assert_equal "Wake up earlier", slideshow.hook_text
  end

  test "optional generation association supports legacy slideshows" do
    assert_nil slideshows(:one).generation
    assert_equal generations(:processing_batch), slideshows(:variant_ready).generation
  end
end