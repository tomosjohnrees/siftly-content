# frozen_string_literal: true

module Siftly
  module Content
    class KeywordPackFilter < Siftly::Filter
      register_as :keyword_pack

      def call(value:, attribute: nil, record: nil, context: {})
        text = normalize_text(value)
        keywords = Array(config.fetch(:keywords, [])).map { |keyword| normalize_text(keyword) }.reject(&:empty?)
        matched_terms = keywords.select { |keyword| text.include?(keyword) }.uniq
        matched = matched_terms.length >= config.fetch(:min_hits, 1).to_i

        result(
          matched: matched,
          score: matched ? matched_terms.length * config.fetch(:weight, 0.4).to_f : 0.0,
          reason: matched ? "Matched #{matched_terms.length} configured keyword #{matched_terms.length == 1 ? "term" : "terms"}" : nil,
          metadata: { matched_terms: matched_terms, attribute: attribute, context_keys: context.keys }
        )
      end

      private

      def normalize_text(value)
        value.to_s.downcase.gsub(/\s+/, " ").strip
      end
    end
  end
end
