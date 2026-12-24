# frozen_string_literal: true

require_relative "lib/postilon/version"

Gem::Specification.new do |spec|
  spec.name = "postilon"
  spec.version = Postilon::VERSION
  spec.summary = "Ruby SDK for the Postilon transactional email API"
  spec.authors = ["Kulina Pte. Ltd."]
  spec.email = ["hello@postilon.com"]
  spec.homepage = "https://postilon.com/docs"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.0"
  spec.files = Dir["lib/**/*.rb"] + %w[README.md LICENSE]
  spec.metadata = {
    "source_code_uri" => "https://github.com/postilon/postilon-ruby",
    "bug_tracker_uri" => "https://github.com/postilon/postilon-ruby/issues",
    "rubygems_mfa_required" => "true"
  }
end
