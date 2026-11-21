require "foobara/all"
require "foobara/ruby_gems_api"
require "foobara/discord_api"

module MilestoneNotifier
  foobara_domain!
end

Foobara::Util.require_directory "#{__dir__}/../src"
