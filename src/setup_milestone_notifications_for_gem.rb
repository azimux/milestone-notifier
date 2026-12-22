module MilestoneNotifier
  class SetupMilestoneNotificationsForGem < Foobara::Command
    description "Track gem and notify slack whenever it crosses a milestone. " \
                "For now, a milestone is defined as the number of downloads increasing by a digit. " \
                "So crossing 100, 1000, 10000, etc."

    inputs do
      gem_name :string, :required
      discord_channel_id :string, :required
    end

    result Types::TrackedGem

    def execute
      create_tracked_gem

      tracked_gem
    end

    attr_accessor :tracked_gem

    def create_tracked_gem
      self.tracked_gem = Types::TrackedGem.create(
        gem_name:,
        discord_channel_id:
      )
    end
  end
end
