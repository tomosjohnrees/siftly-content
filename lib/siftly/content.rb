# frozen_string_literal: true

require "siftly"

require_relative "content/version"
require_relative "content/keyword_pack_filter"
require_relative "content/regex_pattern_filter"
require_relative "content/repetition_filter"

module Siftly
  module Content
    FILTERS = [
      KeywordPackFilter,
      RegexPatternFilter,
      RepetitionFilter
    ].freeze

    def self.register!
      FILTERS.each do |filter|
        Siftly::Registry.register(filter, replace: true, metadata: { plugin: :content })
      end
    end
  end
end

Siftly::Content.register!
