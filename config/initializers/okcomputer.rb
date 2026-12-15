# frozen_string_literal: true

require 'okcomputer'

# /status for 'upness', e.g. for load balancer
# /status/all to show all dependencies
# /status/<name-of-check> for a specific check (e.g. for nagios warning)
OkComputer.mount_at = 'status'
OkComputer.check_in_parallel = true

# Passes when a Solid Queue worker has sent a recent heartbeat
class SolidQueueWorkerCheck < OkComputer::Check
  def check
    if SolidQueue::Process.exists?(kind: 'Worker', last_heartbeat_at: SolidQueue.process_alive_threshold.ago..)
      mark_message 'Solid Queue worker is running.'
    else
      mark_failure
      mark_message 'No Solid Queue worker is running.'
    end
  end
end

# REQUIRED checks, required to pass for /status/all
#  individual checks also avail at /status/<name-of-check>

OkComputer::Registry.register 'ruby_version', OkComputer::RubyVersionCheck.new
OkComputer::Registry.register 'crawl_directory', OkComputer::DirectoryCheck.new(Settings.crawl_directory)
OkComputer::Registry.register 'background_jobs', SolidQueueWorkerCheck.new
