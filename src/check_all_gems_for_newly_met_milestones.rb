require "foobara/ruby_gems_api"

module MilestoneNotifier
  class CheckAllGemsForNewlyMetMilestone < Foobara::Command
    description "For any gem that hasn't been checked in an hour or failed the last time we checked, " \
                "get its current download count and notify if a milestone was crossed"

    ONE_HOUR = 60 * 60

    class Statistics
      attr_accessor :processed_count, :skipped_count

      def initialize
        self.failed = {}
        self.success_count = self.processed_count = self.skipped_count = 0
      end
    end

    result Statistics

    depends_on CheckGemForNewlyMetMilestones

    depends_on_entities Types::TrackedGem

    def execute
      each_tracked_gem do
        check_gem_for_newly_met_milestones
      end

      statistics
    end

    attr_accessor :gem_being_processed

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

    def check_gem_for_newly_met_milestones
      run_subcommand!(CheckGemForNewlyMetMilestones, tracked_gem: gem_being_processed)
    end
  end
end
