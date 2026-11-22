require "foobara/all"
require "foobara/ruby_gems_api"
require "foobara/discord_api"

module MilestoneNotifier
  foobara_domain!

  foobara_depends_on Foobara::DiscordApi,
                     Foobara::RubyGemsApi
end

Foobara::Util.require_directory "#{__dir__}/../src"
