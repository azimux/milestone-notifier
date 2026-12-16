require "foobara/discord_api"
require "foobara/ruby_gems_api"

module MilestoneNotifier
  class CheckGemForNewlyMetMilestones < Foobara::Command
    inputs do
      tracked_gem Types::TrackedGem, :required
    end

    depends_on Foobara::DiscordApi::CreateMessage,
               Foobara::RubyGemsApi::GetGem

    # TODO: add after_fail_or_error and also allow accepting a command class
    # which will just pass the command inputs through to it
    # So: after_fail_or_error RecordFailedCheck
    after_fail do |command:, **|
      RecordFailedCheck.run!(tracked_gem: command.tracked_gem)
    end

    after_error do |command:, **|
      RecordFailedCheck.run!(tracked_gem: command.tracked_gem)
    end

    def execute
      update_last_checked_at

      fetch_download_count
      notify_discord_of_milestone if milestone_crossed?
      # What if we fail after this? We would send the notification twice. Not good!
      update_download_count
      clear_last_failed_at

      nil
    end

    attr_accessor :gem_downloaded_at, :download_count

    def update_last_checked_at
      tracked_gem.last_checked_at = Time.now
    end

    def fetch_download_count
      self.gem_downloaded_at = Time.now

      gem = run_subcommand!(Foobara::RubyGemsApi::GetGem, gem_name:)

      self.download_count = gem.downloads
    end

    def milestone_crossed?
      return false unless tracked_gem.ever_processed?

      download_count.digits.size > tracked_gem.last_download_count.digits.size
    end

    def notify_discord_of_milestone
      content = "Good news everybody! #{gem_name} crossed #{formatted_milestone} downloads!"
      channel_id = discord_channel_id

      run_subcommand!(Foobara::DiscordApi::CreateMessage, content:, channel_id:)
    end

    def clear_last_failed_at
      tracked_gem.last_failed_at = nil
    end

    def gem_name = tracked_gem.gem_name
    def discord_channel_id = tracked_gem.discord_channel_id

    def formatted_milestone
      digit_count = download_count.digits.count

      commas = digit_count / 3
      leading_digits = digit_count % 3
      leading_zeros = leading_digits - 1

      "1" + ("0" * leading_zeros) + (",000" * commas)
    end

    def update_download_count
      tracked_gem.last_download_count = download_count
    end
  end
end
