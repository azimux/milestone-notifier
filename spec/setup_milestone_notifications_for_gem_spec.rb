RSpec.describe MilestoneNotifier::SetupMilestoneNotificationsForGem do
  before do
    Foobara.reset_alls

    Foobara::Persistence.default_crud_driver = Foobara::Persistence::CrudDrivers::InMemory.new
  end

  let(:command) { described_class.new(inputs) }
  let(:outcome) { command.run }
  let(:result) { outcome.result }
  let(:errors) { outcome.errors }
  let(:errors_hash) { outcome.errors_hash }

  let(:inputs) do
    {
      gem_name:,
      discord_channel_id:
    }
  end
  let(:gem_name) { "foobara-discord-api" }
  let(:discord_channel_id) { "some-channel-id" }

  it "is successful" do
    expect(outcome).to be_success
    expect(result).to be_a(MilestoneNotifier::Types::TrackedGem)
  end
end
