# Configure Solid Queue to use the queue database
Rails.application.config.solid_queue.connects_to = { database: { writing: :queue } }
