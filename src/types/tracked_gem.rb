module MilestoneNotifier
  module Types
    class TrackedGem < Foobara::Entity
      attributes do
        id :integer
        gem_name :string, :required
        discord_channel_id :string, :required
        last_download_count :integer, :allow_nil
        last_checked_at :datetime, :allow_nil
        last_failed_at :datetime, :allow_nil
      end

      primary_key :id

      def failed? = !!last_failed_at
      def ever_processed? = !!last_download_count
    end
  end
end
