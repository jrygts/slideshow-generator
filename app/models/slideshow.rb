# frozen_string_literal: true

class Slideshow < ApplicationRecord
  STATUSES = %w[draft generating ready failed].freeze
  CURATION_STATUSES = %w[generated keep discard scheduled].freeze

  belongs_to :user
  belongs_to :generation, optional: true

  validates :topic, presence: true, length: { maximum: 500 }
  validates :tone, presence: true
  validates :num_slides, numericality: { only_integer: true, in: 3..15 }
  validates :status, inclusion: { in: STATUSES }
  validates :curation_status, inclusion: { in: CURATION_STATUSES }

  before_validation :normalize_slides_json

  scope :recent, -> { order(updated_at: :desc) }

  def slides
    Array(slides_json)
  end

  def slide_count
    slides.size
  end

  def generating?
    status == "generating"
  end

  def ready?
    status == "ready"
  end

  def failed?
    status == "failed"
  end

  def display_title
    title.presence || topic.to_s.truncate(60)
  end

  def assign_slides!(raw_slides, caption: nil, tips: nil)
    self.slides_json = Slidesmith::SlideData.normalize_array(raw_slides)
    self.suggested_caption = caption if caption.present?
    self.generation_tips = tips if tips.present?
    self.title = slides.first&.dig("title")&.truncate(120) if title.blank?
    self.status = "ready"
    self.generation_error = nil
    self.last_generated_at = Time.current
  end

  def mark_generating!
    update!(status: "generating", generation_error: nil)
  end

  def mark_failed!(message)
    update!(status: "failed", generation_error: message)
  end

  def keep!
    update!(curation_status: "keep")
  end

  def discard!
    update!(curation_status: "discard")
  end

  def kept?
    curation_status == "keep"
  end

  def discarded?
    curation_status == "discard"
  end

  def hook_text
    hook.presence || slides.first&.dig("title").to_s
  end

  private

  def normalize_slides_json
    self.slides_json = Slidesmith::SlideData.normalize_array(slides_json)
  end
end