# frozen_string_literal: true

require "test_helper"

class GenerationTest < ActiveSupport::TestCase
  test "requires topic and tone" do
    generation = Generation.new(user: users(:one), num_variants: 5, num_slides: 7)

    assert_not generation.valid?
    assert_includes generation.errors[:topic], "can't be blank"
    assert_includes generation.errors[:tone], "can't be blank"
  end

  test "validates num_variants within batch limit" do
    generation = generations(:pending_batch)

    generation.num_variants = 0
    assert_not generation.valid?

    generation.num_variants = 51
    assert_not generation.valid?

    generation.num_variants = 20
    assert generation.valid?
  end

  test "validates num_slides within slide limit" do
    generation = generations(:pending_batch)

    generation.num_slides = 2
    assert_not generation.valid?

    generation.num_slides = 16
    assert_not generation.valid?
  end

  test "validates status is a known batch status" do
    generation = generations(:pending_batch)

    generation.status = "unknown"
    assert_not generation.valid?
    assert_includes generation.errors[:status], "is not included in the list"
  end

  test "belongs to user and has many slideshows" do
    generation = generations(:processing_batch)

    assert_equal users(:one), generation.user
    assert_includes generation.slideshows, slideshows(:variant_ready)
    assert_includes generation.slideshows, slideshows(:variant_generating)
  end

  test "status predicates reflect current batch state" do
    assert generations(:pending_batch).pending?
    assert generations(:processing_batch).processing?
    assert_not generations(:pending_batch).completed?
  end

  test "mark_processing! clears errors and sets status" do
    generation = generations(:pending_batch)
    generation.update!(generation_error: "old error")

    generation.mark_processing!

    assert generation.processing?
    assert_nil generation.generation_error
  end

  test "mark_completed! clears errors and sets status" do
    generation = generations(:processing_batch)

    generation.mark_completed!

    assert generation.completed?
    assert_nil generation.generation_error
  end

  test "mark_failed! stores error message" do
    generation = generations(:pending_batch)

    generation.mark_failed!("OpenRouter timeout")

    assert generation.failed?
    assert_equal "OpenRouter timeout", generation.generation_error
  end

  test "refresh_progress! counts finished variants" do
    generation = generations(:processing_batch)

    generation.refresh_progress!

    assert_equal 1, generation.completed_variants
    assert generation.processing?
  end

  test "refresh_progress! completes batch when all variants are ready" do
    generation = generations(:processing_batch)
    slideshows(:variant_generating).update!(status: "ready", slides_json: [{ title: "Done", bullets: ["Point"], visual_preset: "dark_gradient" }])

    generation.refresh_progress!

    assert_equal 2, generation.completed_variants
    assert generation.completed?
  end

  test "refresh_progress! fails batch when every variant fails" do
    generation = generations(:processing_batch)
    slideshows(:variant_ready).update!(status: "failed", generation_error: "bad response")
    slideshows(:variant_generating).update!(status: "failed", generation_error: "bad response")

    generation.refresh_progress!

    assert generation.failed?
    assert_equal "All variants failed to generate.", generation.generation_error
  end

  test "progress_percent reflects completed variants" do
    generation = generations(:processing_batch)

    assert_equal 50, generation.progress_percent
  end

  test "display_title truncates topic" do
    generation = generations(:pending_batch)
    generation.topic = "a" * 80

    assert_equal 60, generation.display_title.length
    assert generation.display_title.end_with?("...")
  end

  test "recent scope orders by updated_at descending" do
    older = generations(:pending_batch)
    newer = generations(:processing_batch)
    older.update!(updated_at: 2.days.ago)
    newer.update!(updated_at: 1.hour.ago)

    assert_equal [newer, older], Generation.recent.to_a
  end
end