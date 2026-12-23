require_relative "version"

Gem::Specification.new do |spec|
  spec.name = "milestone-notifier"
  spec.version = MilestoneNotifier::VERSION
  spec.authors = ["Miles Georgi", "Nicolás Campos"]
  spec.email = ["azimux@gmail.com", "nicolascampos297@gmail.com"]

  spec.summary = "Notifies discord or wherever when a project milestone is reached so peeps can celebrate!"
  spec.homepage = "https://github.com/azimux/milestone-notifier"
  spec.license = "MPL-2.0"
  spec.required_ruby_version = MilestoneNotifier::MINIMUM_RUBY_VERSION

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"

  spec.files = Dir[
    "lib/**/*",
    "src/**/*",
    "LICENSE*.txt",
    "README.md",
    "CHANGELOG.md"
  ]

  spec.add_dependency "foobara", ">= 0.8.3", "< 2.0.0"
  spec.add_dependency "foobara-discord-api"
  spec.add_dependency "foobara-resque-connector"
  spec.add_dependency "foobara-ruby-gems-api"

  spec.require_paths = ["lib"]
  spec.metadata["rubygems_mfa_required"] = "true"
end
