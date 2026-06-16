# frozen_string_literal: true

module Slidesmith
  class GenerateDeck
    class GenerationError < StandardError; end

    def initialize(slideshow:, user:)
      @slideshow = slideshow
      @user = user
    end

    def call
      validate_quota!
      response = request_completion
      payload = parse_json(response)
      validate_payload!(payload)
      persist_success!(payload)
    end

    private

    attr_reader :slideshow, :user

    def validate_quota!
      return if user.using_own_api_key?
      return if user.can_generate_with_shared_key?

      raise GenerationError, "Monthly generation limit reached (#{Slidesmith::FREE_TIER_MONTHLY_LIMIT}). Add your OpenRouter API key in Settings for unlimited generations."
    end

    def request_completion
      client.chat(
        parameters: {
          model: Slidesmith::DEFAULT_MODEL,
          temperature: 0.8,
          max_tokens: 4096,
          messages: [
            { role: "system", content: Prompts::DeckGenerator::SYSTEM_PROMPT },
            { role: "user", content: user_prompt }
          ]
        }
      )
    rescue Faraday::Error => e
      raise GenerationError, "OpenRouter request failed: #{e.message}"
    end

    def user_prompt
      Prompts::DeckGenerator.build(
        topic: slideshow.topic,
        tone: slideshow.tone,
        num_slides: slideshow.num_slides,
        extra_context: slideshow.extra_context
      )
    end

    def client
      OpenAI::Client.new(
        access_token: api_key,
        uri_base: "https://openrouter.ai/api/v1",
        request_timeout: 120,
        extra_headers: {
          "HTTP-Referer" => "https://slidesmith.app",
          "X-Title" => "Slidesmith"
        }
      )
    end

    def api_key
      key = user.openrouter_api_key.presence || ENV["OPENROUTER_API_KEY"]
      raise GenerationError, "No OpenRouter API key configured. Add one in Settings or set OPENROUTER_API_KEY." if key.blank?

      key
    end

    def parse_json(response)
      content = response.dig("choices", 0, "message", "content").to_s
      raise GenerationError, "Empty response from model." if content.blank?

      JSON.parse(strip_markdown(content))
    rescue JSON::ParserError
      raise GenerationError, "Model returned invalid JSON. Please try again."
    end

    def strip_markdown(content)
      cleaned = content.strip
      cleaned = cleaned.gsub(/\A```(?:json)?\s*/i, "").gsub(/\s*```\z/, "")
      cleaned.strip
    end

    def validate_payload!(payload)
      slides = payload["slides"]
      raise GenerationError, "Response missing slides array." unless slides.is_a?(Array) && slides.any?

      if slides.size != slideshow.num_slides
        Rails.logger.info("[Slidesmith] Expected #{slideshow.num_slides} slides, got #{slides.size}")
      end
    end

    def persist_success!(payload)
      slideshow.assign_slides!(
        payload["slides"],
        caption: payload["suggested_caption"],
        tips: payload["generation_tips"]
      )
      slideshow.title = payload["title"].to_s.strip if payload["title"].present?
      slideshow.save!
      user.record_generation!
    end
  end
end