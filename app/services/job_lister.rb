# frozen_string_literal: true

# Lists the ActiveRecord objects for the currently running jobs.
class JobLister
  def self.list
    new.list
  end

  def list
    GlobalID::Locator.locate_many(gids)
  end

  private

  def gids
    SolidQueue::ClaimedExecution.includes(:job).filter_map do |execution|
      execution.job.arguments.dig('arguments', 0, '_aj_globalid')
    end
  end
end
