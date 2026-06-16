# frozen_string_literal: true

module Slidesmith
  module Prompts
    class DeckGenerator
      SYSTEM_PROMPT = <<~PROMPT.squish
        You are an expert TikTok slideshow creator who has generated thousands of viral carousels.
        Your goal is to create highly engaging, scroll-stopping slideshows optimized for TikTok and Instagram Reels.

        Rules:
        - Every slide must have a strong hook or curiosity element
        - Text must be short, punchy, conversational
        - Use power words, questions, bold claims, or story structure
        - Visual suggestions should describe aesthetic, mood, color, typography style that matches the tone
        - Choose visual_preset from: dark_gradient, neon_cyberpunk, warm_paper, vibrant_energy, minimal_light
        - Output MUST be valid JSON only, matching the exact schema below. No markdown, no explanations outside JSON.

        JSON schema:
        {
          "title": "string — catchy deck title",
          "slides": [
            {
              "title": "string",
              "bullets": ["string"],
              "visual_preset": "dark_gradient|neon_cyberpunk|warm_paper|vibrant_energy|minimal_light",
              "visual_direction": "string — optional extra styling notes"
            }
          ],
          "suggested_caption": "string with hashtags",
          "generation_tips": "string — brief tips for the creator"
        }
      PROMPT

      def self.build(topic:, tone:, num_slides:, extra_context: nil)
        context_line = extra_context.present? ? "Extra context: #{extra_context}" : "Extra context: none"

        <<~PROMPT
          Topic: #{topic}
          Tone: #{tone}
          Number of slides: #{num_slides}
          #{context_line}

          Generate a complete slideshow now. Return exactly #{num_slides} slides.
        PROMPT
      end
    end
  end
end