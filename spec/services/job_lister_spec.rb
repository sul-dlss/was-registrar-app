# frozen_string_literal: true

require 'rails_helper'

RSpec.describe JobLister do
  subject(:fetch_months) { described_class.list }

  let(:collection) { create(:ar_collection) }
  let(:fetch_month) { create(:fetch_month, collection:) }

  after do
    SolidQueue::Job.destroy_all
    SolidQueue::Process.destroy_all
  end

  context 'when there are no current jobs' do
    it 'returns no FetchMonths' do
      expect(fetch_months).to be_empty
    end
  end

  context 'when there are current jobs' do
    before do
      job = SolidQueue::Job.enqueue(FetchJob.new(fetch_month))
      process = SolidQueue::Process.create!(kind: 'Worker', name: 'worker', pid: 1, last_heartbeat_at: Time.current)
      SolidQueue::ClaimedExecution.create!(job:, process:)
      # A queued, unclaimed job is not running.
      SolidQueue::Job.enqueue(FetchJob.new(create(:fetch_month, collection:)))
    end

    it 'returns FetchMonths for those jobs' do
      expect(fetch_months).to eq([fetch_month])
    end
  end
end
