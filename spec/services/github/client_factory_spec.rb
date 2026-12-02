# frozen_string_literal: true

require "rails_helper"

RSpec.describe Github::ClientFactory do
  it "builds an Octokit client with the token, endpoint, and auto-pagination" do
    client = described_class.build(token: "test-token", api_endpoint: "https://git.example.test/api/v3")

    expect(client).to be_a(Octokit::Client)
    expect(client.access_token).to eq("test-token")
    expect(client.api_endpoint).to eq("https://git.example.test/api/v3/")
    expect(client.auto_paginate).to be(true)
  end

  it "falls back to the configured GitHub API endpoint" do
    client = described_class.build(token: "test-token")

    expect(client.api_endpoint).to eq("#{Rails.application.config.x.github.api_endpoint}/")
  end

  it "requires a token" do
    expect {
      described_class.build(token: "")
    }.to raise_error(ArgumentError, "GitHub token is required")
  end
end
