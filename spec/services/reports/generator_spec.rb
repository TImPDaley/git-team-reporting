# frozen_string_literal: true

require "rails_helper"

RSpec.describe Reports::Generator do
  let(:team) { create(:team) }
  let!(:member) { create(:team_member, team: team, name: "Alice", github_username: "alice", email: "alice@example.com") }
  let(:repository) { create(:repository, team: team, owner: "example-org", name: "demo") }
  let(:start_date) { Date.new(2026, 8, 1) }
  let(:end_date) { Date.new(2026, 8, 7) }
  let(:client) { instance_double(Octokit::Client) }
  let(:activity) do
    Github::ActivityFetcher::Activity.new(
      repo_full_name: "example-org/demo",
      start_date: start_date,
      end_date: end_date,
      commits: [
        Github::ActivityFetcher::CommitRecord.new(
          sha: "abc",
          author_login: "alice",
          author_email: "alice@example.com",
          author_name: "Alice",
          committer_login: "alice",
          committer_email: "alice@example.com",
          committer_name: "Alice",
          authored_at: Time.zone.parse("2026-08-02 10:00"),
          committed_at: Time.zone.parse("2026-08-02 10:00"),
          additions: 10,
          deletions: 2
        )
      ],
      pull_requests: [],
      reviews: [],
      issues: []
    )
  end

  it "raises when the token is blank" do
    expect {
      described_class.call(
        repository: repository,
        start_date: start_date,
        end_date: end_date,
        token: ""
      )
    }.to raise_error(Github::ConfigurationError, "A GitHub personal access token is required.")
  end

  it "orchestrates fetch, matching, and aggregation without calling GitHub" do
    allow(Github::ClientFactory).to receive(:build)
      .with(token: "test-token", api_endpoint: nil)
      .and_return(client)
    allow(Github::ActivityFetcher).to receive(:call).with(
      client: client,
      owner: "example-org",
      repo: "demo",
      start_date: start_date,
      end_date: end_date
    ).and_return(activity)

    result = described_class.call(
      repository: repository,
      start_date: start_date,
      end_date: end_date,
      token: "test-token",
      token_source: :session
    )

    expect(Github::ClientFactory).to have_received(:build)
    expect(Github::ActivityFetcher).to have_received(:call)
    expect(result.repository).to eq(repository)
    expect(result.team).to eq(team)
    expect(result.token_source).to eq(:session)
    expect(result.date_range.start_date).to eq(start_date)
    expect(result.date_range.end_date).to eq(end_date)
    expect(result.date_range.preset).to eq("custom")

    alice_metrics = result.metrics.developers.find { |developer| developer.team_member == member }
    expect(alice_metrics).to be_matched
    expect(alice_metrics.commits).to eq(1)
    expect(alice_metrics.lines_added).to eq(10)
    expect(alice_metrics.lines_deleted).to eq(2)
    expect(result.metrics.unique_contributors).to eq(1)
    expect(result.metrics.team_totals[:commits]).to eq(1)
    expect(result.metrics.repo_totals[:commits]).to eq(1)
    expect(result.metrics.unmatched_contributors).to be_empty
    expect(result.generated_at).to be_within(1.second).of(Time.current)
  end
end
