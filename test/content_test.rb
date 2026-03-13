# frozen_string_literal: true

require_relative "test_helper"

class SiftlyContentTest < Minitest::Test
  def test_keyword_pack_filter_matches_multiple_terms
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :keyword_pack
      config.filter :keyword_pack do |filter|
        filter.keywords = ["seo agency", "buy backlinks", "guest post"]
        filter.weight = 0.3
      end
    end

    result = Siftly.check(value: "Our SEO agency can buy backlinks and place a guest post today.")

    assert result.spam?
    assert_in_delta 0.9, result.score, 0.001
    assert_equal [:keyword_pack], result.matches.map(&:filter)
    assert_equal ["seo agency", "buy backlinks", "guest post"], result.matches.first.metadata[:matched_terms]
  end

  def test_regex_pattern_filter_detects_configured_patterns
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :regex_pattern
      config.filter :regex_pattern do |filter|
        filter.patterns = [/whatsapp/i, /telegram/i]
        filter.weight = 0.4
      end
    end

    result = Siftly.check(value: "Move this to WhatsApp or Telegram for the offer.")

    assert result.spam?
    assert_in_delta 0.8, result.score, 0.001
    assert_equal [:regex_pattern], result.matches.map(&:filter)
  end

  def test_repetition_filter_detects_low_entropy_text
    Siftly.configure do |config|
      config.aggregator = :any
      config.use :repetition
      config.filter :repetition do |filter|
        filter.weight = 0.6
        filter.max_repeated_char_run = 5
      end
    end

    result = Siftly.check(value: "Hellooooooo buy buy buy")

    assert result.spam?
    assert_in_delta 0.6, result.score, 0.001
    assert_equal [:repetition], result.matches.map(&:filter)
  end

  def test_content_filters_compose_with_score_aggregation
    Siftly.configure do |config|
      config.aggregator = :score
      config.threshold = 1.0
      config.use :keyword_pack
      config.use :repetition

      config.filter :keyword_pack do |filter|
        filter.keywords = ["growth hack"]
        filter.weight = 0.5
      end

      config.filter :repetition do |filter|
        filter.weight = 0.6
        filter.max_repeated_char_run = 4
      end
    end

    result = Siftly.check(value: "Growth hack!!!!!!!!!")

    assert result.spam?
    assert_in_delta 1.1, result.score, 0.001
    assert_equal %i[keyword_pack repetition], result.matches.map(&:filter).sort
  end
end
