# frozen_string_literal: true

require_relative "lib/siftly/content/version"

Gem::Specification.new do |spec|
  spec.name = "siftly-content"
  spec.version = Siftly::Content::VERSION
  spec.authors = ["Tomos Rees"]

  spec.summary = "Text-content filters for the Siftly spam filtering core."
  spec.description = "Siftly::Content provides deterministic keyword, regex, and repetition filters for contact-form spam detection."
  spec.homepage = "https://github.com/tomosjohnrees/siftly-content"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2"

  spec.metadata["source_code_uri"] = spec.homepage

  spec.files = Dir.glob("{lib,test}/**/*") + %w[Gemfile LICENSE README.md Rakefile siftly-content.gemspec]
  spec.require_paths = ["lib"]

  spec.add_dependency "siftly", "~> 0.1.0"

  spec.add_development_dependency "minitest", "= 6.0.2"
  spec.add_development_dependency "rake", "~> 13.0"
end
