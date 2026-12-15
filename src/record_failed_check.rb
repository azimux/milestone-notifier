require "foobara/discord_api"
require "foobara/ruby_gems_api"

module MilestoneNotifier
  class RecordFailedCheck < Foobara::Command
    inputs do
      tracked_gem Types::TrackedGem, :required
    end

    def execute
      update_last_checked_at
      update_last_failed_at

      nil
    end

    def update_last_checked_at
      tracked_gem.last_checked_at = Time.now
    end

    def update_last_failed_at
      tracked_gem.last_failed_at = Time.now
    end
  end
end
