# frozen_string_literal: true

module SlideshowsHelper
  def status_badge_class(status)
    case status
    when "ready" then "bg-emerald-500/20 text-emerald-300 ring-emerald-500/30"
    when "generating" then "bg-amber-500/20 text-amber-300 ring-amber-500/30"
    when "failed" then "bg-rose-500/20 text-rose-300 ring-rose-500/30"
    else "bg-slate-500/20 text-slate-300 ring-slate-500/30"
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
      "bg-gradient-to-br from-slate-950 via-indigo-950 to-fuchsia-950 text-white"
    when "warm_paper"
      "bg-gradient-to-br from-amber-50 via-orange-50 to-rose-100 text-stone-900"
    when "vibrant_energy"
      "bg-gradient-to-br from-rose-500 via-orange-500 to-yellow-400 text-white"
    when "minimal_light"
      "bg-white text-slate-900"
    else
      "bg-gradient-to-br from-slate-900 via-slate-800 to-slate-950 text-white"
    end
  end
end