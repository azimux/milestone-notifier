require_relative "version"

source "https://rubygems.org"
ruby MilestoneNotifier::MINIMUM_RUBY_VERSION

gemspec

# gem "foobara", path: "../../foobara/foobara"
# gem "foobara-resque-connector", path: "../../foobara/resque-connector"

gem "foobara-dotenv-loader", "< 2.0.0"

gem "rake"

group :development do
  gem "foob"
  gem "foobara-rubocop-rules", ">= 1.0.0"
  gem "guard-rspec"
  gem "rubocop-rake"
  gem "rubocop-rspec"
end

group :development, :test do
  gem "irb"
  gem "pry"
  gem "pry-byebug"
end

group :test do
  gem "foobara-spec-helpers", "< 2.0.0"
  gem "rspec"
  gem "rspec-its"
  gem "ruby-prof"
  gem "simplecov"
  gem "vcr"
  gem "webmock"
end
