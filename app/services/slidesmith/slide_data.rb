# frozen_string_literal: true

module Slidesmith
  class SlideData
    def self.normalize_array(raw)
      Array(raw).map.with_index(1) do |slide, index|
        normalize_slide(slide, order: index)
      end
    end

    def self.normalize_slide(slide, order:)
      data = slide.is_a?(Hash) ? slide.stringify_keys : {}
      preset = data["visual_preset"].presence || "dark_gradient"
      preset = "dark_gradient" unless Slidesmith::VISUAL_PRESETS.key?(preset)

      {
        "id" => data["id"].presence || SecureRandom.uuid,
        "order" => data["order"].presence || order,
        "title" => data["title"].to_s.strip,
        "bullets" => Array(data["bullets"]).map { |b| b.to_s.strip }.reject(&:blank?),
        "visual_preset" => preset,
        "visual_direction" => data["visual_direction"].to_s.strip
      }
    end

    def self.blank_slide(order:)
      normalize_slide(
        {
          "title" => "New slide",
          "bullets" => ["Add your first point here"],
          "visual_preset" => "dark_gradient"
        },
        order: order
      )
    end
  end
end