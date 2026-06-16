# frozen_string_literal: true

module Slidesmith
  FREE_TIER_MONTHLY_LIMIT = ENV.fetch("FREE_TIER_MONTHLY_LIMIT", "8").to_i
  DEFAULT_MODEL = ENV.fetch("OPENROUTER_MODEL", "openai/gpt-4o-mini")
  TONE_PRESETS = [
    "Educational",
    "Hype / Motivational",
    "Casual / Fun",
    "Professional",
    "Storytime",
    "Controversial / Hot Take",
    "Inspirational"
  ].freeze
  VISUAL_PRESETS = {
    "dark_gradient" => "Dark gradient — bold white text, high contrast, modern minimalist",
    "neon_cyberpunk" => "Neon cyberpunk — dark base, electric accent glow, futuristic",
    "warm_paper" => "Warm paper — cream tones, soft shadows, editorial feel",
    "vibrant_energy" => "Vibrant energy — saturated colors, punchy contrast, upbeat",
    "minimal_light" => "Minimal light — clean white, dark text, airy spacing"
  }.freeze
end