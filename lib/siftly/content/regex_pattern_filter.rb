# frozen_string_literal: true

module Siftly
  module Content
    class RegexPatternFilter < Siftly::Filter
      register_as :regex_pattern

      def call(value:, attribute: nil, record: nil, context: {})
        text = value.to_s
        patterns = Array(config.fetch(:patterns, []))
        matches = patterns.map do |pattern|
          regex = pattern.is_a?(Regexp) ? pattern : Regexp.new(pattern.to_s, Regexp::IGNORECASE)
          regex.source if text.match?(regex)
        end.compact

        matched = matches.length >= config.fetch(:min_hits, 1).to_i

        result(
          matched: matched,
          score: matched ? matches.length * config.fetch(:weight, 0.5).to_f : 0.0,
          reason: matched ? "Matched #{matches.length} configured content pattern #{matches.length == 1 ? "rule" : "rules"}" : nil,
          metadata: { matched_patterns: matches, attribute: attribute, context_keys: context.keys }
        )
      end
    end
  end
end
