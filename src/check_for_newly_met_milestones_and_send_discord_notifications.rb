require "foobara/discord_api"
require "foobara/ruby_gems_api"

module MilestoneNotifier
  class CheckForNewlyMetMilestonesAndSendDiscordNotifications < Foobara::Command
    description "For any gem that hasn't been checked in an hour or failed the last time we checked, " \
                "get its current download count and notify if a milestone was crossed"

    ONE_HOUR = 60 * 60

    class Statistics
      attr_accessor :failed, :success_count, :processed_count, :skipped_count

      def initialize
        self.failed = {}
        self.success_count = self.processed_count = self.skipped_count = 0
      end

      def failed_count = failed.size
    end

    result Statistics

    depends_on Foobara::DiscordApi::CreateMessage,
               Foobara::RubyGemsApi::GetGem

    depends_on_entities Types::TrackedGem

    def execute
      each_tracked_gem do
        fetch_download_count
        notify_discord_of_milestone if milestone_crossed?
        update_download_count
      end

      statistics
    end

    attr_accessor :gem_being_processed, :gem_downloaded_at, :download_count

    def each_tracked_gem
      Types::TrackedGem.all.each do |tracked_gem|
        if tracked_gem.last_checked_at && !tracked_gem.failed?
          if Time.now - tracked_gem.last_checked_at < ONE_HOUR
            statistics.skipped_count += 1
            next
          end
        end

        statistics.processed_count += 1

        self.gem_being_processed = tracked_gem

        tracked_gem.last_checked_at = Time.now

        yield

        statistics.success_count += 1
        tracked_gem.last_failed_at = nil
      rescue => e
        # TODO: call a subcommand and make this command fail
        statistics.failed[tracked_gem] = e

        tracked_gem.last_failed_at = Time.now
      end
    end

    def statistics
      @statistics ||= Statistics.new
    end

    def fetch_download_count
      self.gem_downloaded_at = Time.now

      gem = run_subcommand!(Foobara::RubyGemsApi::GetGem, gem_name: gem_being_processed.gem_name)

      self.download_count = gem.downloads
    end

    def milestone_crossed?
      return false unless gem_being_processed.ever_processed?

      download_count.digits.size > gem_being_processed.last_download_count.digits.size
    end

    def notify_discord_of_milestone
      content = "Good news everybody! #{gem_name} crossed #{formatted_milestone} downloads!"
      channel_id = discord_channel_id

      run_subcommand!(Foobara::DiscordApi::CreateMessage, content:, channel_id:)
    end

    def gem_name = gem_being_processed.gem_name
    def discord_channel_id = gem_being_processed.discord_channel_id

    def formatted_milestone
      digit_count = download_count.digits.count

      commas = digit_count / 3
      leading_digits = digit_count % 3
      leading_zeros = leading_digits - 1

      "1" + ("0" * leading_zeros) + (",000" * commas)
    end

    def update_download_count
      gem_being_processed.last_download_count = download_count
    end
  end
end
