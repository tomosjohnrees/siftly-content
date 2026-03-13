# Siftly::Content

`siftly-content` gives you generic text-matching building blocks. Use it when you want custom keyword packs, regex rules, or low-entropy checks without depending on a pre-baked spam vocabulary.

## Installation

```ruby
gem "siftly"
gem "siftly-content"
```

```ruby
require "siftly"
require "siftly/content"
```

Requiring the gem registers its filters. It does not enable them.

## What This Gem Registers

- `:keyword_pack`
- `:regex_pattern`
- `:repetition`

All three filters inspect `value:` only.

## Quick Start

```ruby
Siftly.configure do |config|
  config.aggregator = :score
  config.threshold = 1.0

  config.use :keyword_pack
  config.use :repetition

  config.filter :keyword_pack do |filter|
    filter.keywords = ["seo agency", "buy backlinks", "guest post"]
    filter.min_hits = 2
    filter.weight = 0.3
  end

  config.filter :repetition do |filter|
    filter.max_repeated_char_run = 5
    filter.weight = 0.6
  end
end

result = Siftly.check(value: "Our SEO agency can buy backlinks!!!!!!!!!", attribute: :message)

result.spam?                  # => true
result.matches.map(&:filter)  # => [:keyword_pack, :repetition]
```

## Filter Reference

### `:keyword_pack`

Use this when you want phrase matching without writing regex.

It matches when:

- normalized input contains at least `min_hits` configured keywords

Default behavior:

- `keywords` default to `[]`
- `min_hits` = `1`
- score = `matched_terms * weight`
- `weight` = `0.4`

Configuration keys:

- `keywords`
- `min_hits`
- `weight`

Important behavior:

- input and keywords are only lowercased and whitespace-collapsed
- matching is substring-based, not token-based
- `backlink` will match `backlinks`
- assigning `keywords` replaces the list; there is no built-in content vocabulary here

Use `:regex_pattern` instead if you need word boundaries or more exact matching.

### `:regex_pattern`

Use this when matching logic is too specific for substring search.

It matches when:

- raw text matches at least `min_hits` configured patterns

Default behavior:

- `patterns` default to `[]`
- `min_hits` = `1`
- score = `matched_patterns * weight`
- `weight` = `0.5`

Configuration keys:

- `patterns`
- `min_hits`
- `weight`

Important behavior:

- string patterns are compiled with `Regexp::IGNORECASE`
- `Regexp` objects are used as-is
- the filter stores matched regex sources in metadata, not the actual text spans

Example:

```ruby
Siftly.configure do |config|
  config.use :regex_pattern

  config.filter :regex_pattern do |filter|
    filter.patterns = [/\bguest\s+post\b/i, /\bbuy\s+backlinks?\b/i]
    filter.min_hits = 1
  end
end
```

### `:repetition`

Use this for low-entropy text such as `!!!!!!!!`, `aaaaaa`, or the same token repeated over and over.

It matches when either condition is true:

- longest repeated character run is at least `max_repeated_char_run`
- highest repeated token count is at least `max_repeated_token_count`

Default behavior:

- `max_repeated_char_run` = `6`
- `max_repeated_token_count` = `3`
- score = `weight`
- `weight` = `0.5`

Important behavior:

- token repetition only looks at lowercase alphanumeric tokens matched by `/[a-z0-9]+/`
- punctuation-only repetition still triggers through the repeated-character path
- repeated-token scoring is binary; it does not scale with the count once matched

## When To Use This Gem

- Use `siftly-content` when you want primitives.
- Use `siftly-marketing` when the built-in SEO and growth vocabulary already fits your problem.
- Use both only if you can explain why each exists. Throwing both into `aggregator = :any` is sloppy and will over-flag.
