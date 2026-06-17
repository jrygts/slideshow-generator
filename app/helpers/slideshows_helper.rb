# frozen_string_literal: true

module SlideshowsHelper
  def status_badge_class(status)
    case status
    when "ready" then "glass-badge-ready"
    when "generating" then "glass-badge-generating"
    when "failed" then "glass-badge-failed"
    else "glass-badge-draft"
    end
  end

  def visual_preset_options
    Slidesmith::VISUAL_PRESETS.map do |key, label|
      [label, key]
    end
  end

  def slide_preview_classes(preset)
    case preset
    when "neon_cyberpunk"
      "bg-gradient-to-br from-[#040404] via-[#397684] to-[#0a0a0c] text-[#f5f5f7]"
    when "warm_paper"
      "bg-gradient-to-br from-[#de8c9d]/35 via-[#f5f5f7] to-[#de8c9d]/20 text-[#040404]"
    when "vibrant_energy"
      "bg-gradient-to-br from-[#fe2858] via-[#de8c9d] to-[#2af0ea] text-[#040404]"
    when "minimal_light"
      "bg-[#f5f5f7] text-[#040404]"
    else
      "bg-gradient-to-br from-[#040404] via-[#0a0a0c] to-[#397684] text-[#f5f5f7]"
    end
  end
end