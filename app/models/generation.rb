# frozen_string_literal: true

class Generation < ApplicationRecord
  STATUSES = %w[pending processing completed failed].freeze
  VARIANT_LIMIT = 1..50
  SLIDE_LIMIT = 3..15

  belongs_to :user
  has_many :slideshows, dependent: :destroy

  validates :topic, presence: true, length: { maximum: 500 }
  validates :tone, presence: true
  validates :num_slides, numericality: { only_integer: true, in: SLIDE_LIMIT }
  validates :num_variants, numericality: { only_integer: true, in: VARIANT_LIMIT }
  validates :status, inclusion: { in: STATUSES }
  validates :completed_variants, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  scope :recent, -> { order(updated_at: :desc) }

  def pending?
    status == "pending"
  end

  def processing?
    status == "processing"
  end

  def completed?
    status == "completed"
  end

  def failed?
    status == "failed"
  end

  def mark_processing!
    update!(status: "processing", generation_error: nil)
  end

  def mark_completed!
    update!(status: "completed", generation_error: nil)
  end

  def mark_failed!(message)
    update!(status: "failed", generation_error: message)
  end

  def refresh_progress!
    finished = slideshows.where(status: %w[ready failed]).count
    update!(completed_variants: finished)

    if finished >= num_variants
      if slideshows.where(status: "ready").any?
        mark_completed!
      else
        mark_failed!("All variants failed to generate.")
      end
    end
  end

  def progress_percent
    return 0 if num_variants.zero?

    ((completed_variants.to_f / num_variants) * 100).round
  end

  def display_title
    topic.to_s.truncate(60)
  end
end