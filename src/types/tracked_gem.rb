module MilestoneNotifier
  module Types
    class TrackedGem < Foobara::Entity
      attributes do
        id :integer
        gem_name :string, :required
        discord_channel_id :string, :required
        last_download_count :integer, :allow_nil
      end

      primary_key :id
    end
  end
end
