RSpec.describe MilestoneNotifier::CheckAllGemsForNewlyMetMilestones do
  before do
    Foobara.reset_alls

    Foobara::Persistence.default_crud_driver = Foobara::Persistence::CrudDrivers::InMemory.new
  end

  let(:command) { described_class.new }
  let(:outcome) { command.run }
  let(:result) { outcome.result }
  let(:errors) { outcome.errors }
  let(:errors_hash) { outcome.errors_hash }

  def run_job!(expect_failure: false)
    worker = Resque::Worker.new(:general)

    expect(worker.work_one_job).to be(true)
    expect(Resque.size(:general)).to be(0)

    expect(Resque::Failure.count).to be(expect_failure ? 1 : 0)
  end

  context "when there's no tracked gems" do
    it "is successful" do
      expect(outcome).to be_success
      expect(result).to be_a(described_class::Statistics)
      expect(result.failed).to eq({})
      expect(result.failed_count).to be(0)
      expect(result.success_count).to be(0)
      expect(result.processed_count).to be(0)
    end
  end

  context "when there's tracked gems" do
    let!(:tracked_gem) do
      MilestoneNotifier::SetupMilestoneNotificationsForGem.run!(inputs)
    end
    let(:inputs) do
      { gem_name:, discord_channel_id: }
    end
    let(:gem_name) { "foobara-discord-api" }
    let(:discord_channel_id) { ENV.fetch("DISCORD_CHANNEL_ID") }

    it "is successful", vcr: { record: :none } do
      expect(outcome).to be_success
      expect(result).to be_a(described_class::Statistics)

      expect(result.failed).to eq({})
      expect(result.failed_count).to be(0)
      expect(result.success_count).to be(1)
      expect(result.processed_count).to be(1)
    end

    context "when there's an unexpected error enqueuing the check" do
      before do
        allow_any_instance_of(MilestoneNotifier::CheckGemForNewlyMetMilestonesAsync).to receive(:execute) { raise "kaboom!" }
      end

      it "has the failure in the result", vcr: { record: :none } do
        expect(outcome).to be_success
        expect(result).to be_a(described_class::Statistics)

        expect(result.processed_count).to be(1)
        expect(result.failed_count).to be(1)
        expect(result.success_count).to be(0)

        expect(result.failed.values.first.message).to eq("kaboom!")
      end
    end

    # TODO: move this to a spec for that command specifically
    context "when the job runs and fails" do
      before do
        allow_any_instance_of(MilestoneNotifier::CheckGemForNewlyMetMilestones).to receive(:execute) { raise "kaboom!" }
      end

      it "runs the RecordFailedCheck", vcr: { record: :none } do
        expect_any_instance_of(MilestoneNotifier::RecordFailedCheck).to receive(:execute).and_call_original

        expect(outcome).to be_success
        expect(result).to be_a(described_class::Statistics)

        expect(result.processed_count).to be(1)
        expect(result.failed_count).to be(0)
        expect(result.success_count).to be(1)

        run_job!(expect_failure: true)
      end
    end

    context "when we check twice quickly" do
      before do
        described_class.run!
      end

      it "does nothing", vcr: { record: :none } do
        expect_any_instance_of(Foobara::DiscordApi::CreateMessage).to_not receive(:execute)

        expect(outcome).to be_success
        expect(result.failed).to eq({})
        expect(result.failed_count).to be(0)
        expect(result.success_count).to be(0)
        expect(result.processed_count).to be(0)
        expect(result.skipped_count).to be(1)
      end
    end

    context "when we cross a milestone" do
      before do
        statistics = described_class.run!

        expect(statistics.failed).to eq({})

        run_job!

        command_class = described_class

        stub_class("MilestoneNotifier::SendTrackedGemToThePastAndDecreaseDownloadCount", Foobara::Command) do
          result MilestoneNotifier::Types::TrackedGem

          def execute
            load_tracked_gem
            send_to_past
            decrease_downloads

            tracked_gem
          end

          attr_accessor :tracked_gem

          def load_tracked_gem = self.tracked_gem = MilestoneNotifier::Types::TrackedGem.first
          define_method(:send_to_past) { tracked_gem.last_checked_at -= command_class::ONE_HOUR }
          def decrease_downloads = tracked_gem.last_download_count /= 10
        end.run!
      end

      it "notifies discord", vcr: { record: :none } do
        expect_any_instance_of(Foobara::DiscordApi::CreateMessage).to receive(:execute).and_call_original

        expect(outcome).to be_success
        expect(result.failed).to eq({})
        expect(result.failed_count).to be(0)
        expect(result.success_count).to be(1)
        expect(result.processed_count).to be(1)

        run_job!
      end
    end
  end
end
