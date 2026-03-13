# frozen_string_literal: true

module Siftly
  module Content
    class RepetitionFilter < Siftly::Filter
      register_as :repetition

      def call(value:, attribute: nil, record: nil, context: {})
        text = value.to_s
        max_char_run = longest_char_run(text)
        repeated_token_count = repeated_tokens(text).values.max.to_i
        char_threshold = config.fetch(:max_repeated_char_run, 6).to_i
        token_threshold = config.fetch(:max_repeated_token_count, 3).to_i

        matched = max_char_run >= char_threshold || repeated_token_count >= token_threshold
        metadata = {
          max_char_run: max_char_run,
          repeated_token_count: repeated_token_count,
          attribute: attribute,
          context_keys: context.keys
        }

        result(
          matched: matched,
          score: matched ? config.fetch(:weight, 0.5).to_f : 0.0,
          reason: matched ? "Detected low-entropy repeated characters or repeated tokens" : nil,
          metadata: metadata
        )
      end

      private

      def longest_char_run(text)
        text.to_s.chars.chunk_while { |left, right| left == right }.map(&:length).max.to_i
      end

      def repeated_tokens(text)
        tokens = text.to_s.downcase.scan(/[a-z0-9]+/)
        counts = tokens.each_with_object({}) do |token, tally|
          tally[token] = tally.fetch(token, 0) + 1
        end
        counts.select { |_token, count| count > 1 }
      end
    end
  end
end
