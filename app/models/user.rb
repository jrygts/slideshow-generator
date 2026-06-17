# frozen_string_literal: true

class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  encrypts :openrouter_api_key

  has_many :generations, dependent: :destroy
  has_many :slideshows, dependent: :destroy

  def using_own_api_key?
    openrouter_api_key.present?
  end

  def reset_generation_quota_if_needed!
    today = Date.current
    if last_generation_reset.nil? || last_generation_reset.month != today.month || last_generation_reset.year != today.year
      update!(generations_this_month: 0, last_generation_reset: today)
    end
  end

  def can_generate_with_shared_key?
    reset_generation_quota_if_needed!
    generations_this_month < Slidesmith::FREE_TIER_MONTHLY_LIMIT
  end

  def generations_remaining
    reset_generation_quota_if_needed!
    [Slidesmith::FREE_TIER_MONTHLY_LIMIT - generations_this_month, 0].max
  end

  def record_generation!
    return if using_own_api_key?

    reset_generation_quota_if_needed!
    increment!(:generations_this_month)
  end
end