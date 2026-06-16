# frozen_string_literal: true

class GenerateSlideshowJob < ApplicationJob
  queue_as :default

  retry_on Faraday::TimeoutError, wait: :polynomially_longer, attempts: 2
  retry_on Faraday::ConnectionFailed, wait: :polynomially_longer, attempts: 2

  def perform(slideshow_id)
    slideshow = Slideshow.find(slideshow_id)
    user = slideshow.user

    slideshow.mark_generating!
    Slidesmith::GenerateDeck.new(slideshow: slideshow, user: user).call
  rescue Slidesmith::GenerateDeck::GenerationError => e
    slideshow.mark_failed!(e.message)
  rescue StandardError => e
    Rails.logger.error("[GenerateSlideshowJob] #{e.class}: #{e.message}")
    slideshow.mark_failed!("Something went wrong. Please try again.")
    raise
  end
end