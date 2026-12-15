# frozen_string_literal: true

# How long in-flight jobs (e.g., long WARC fetches) get to finish on shutdown; puppet may set this for hotswap deploys.
SolidQueue.shutdown_timeout = ENV.fetch('SOLID_QUEUE_SHUTDOWN_TIMEOUT', 5).to_i.seconds
