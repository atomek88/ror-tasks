# frozen_string_literal: true

# Sidekiq configuration for Redis connection and Web UI authentication

Sidekiq.configure_server do |config|
  config.redis = { url: ENV.fetch("REDIS_URL", "redis://localhost:6379/1") }

  # Lifecycle hooks
  config.on(:startup) do
    Rails.logger.info "[Sidekiq] Server started with #{Sidekiq.options[:concurrency]} workers"

    # Load sidekiq-cron schedule
    schedule_file = Rails.root.join("config/sidekiq_cron.yml")
    if File.exist?(schedule_file)
      Sidekiq::Cron::Job.load_from_hash(YAML.load_file(schedule_file))
      Rails.logger.info "[Sidekiq] Loaded cron schedule from #{schedule_file}"
    end
  end

  config.on(:shutdown) do
    Rails.logger.info "[Sidekiq] Server shutting down"
  end
end

Sidekiq.configure_client do |config|
  config.redis = { url: ENV.fetch("REDIS_URL", "redis://localhost:6379/1") }
end

# Sidekiq Web UI Authentication
# Only allow access to admin users or in development
require "sidekiq/web"

Sidekiq::Web.use(Rack::Auth::Basic) do |username, password|
  # In production, use environment variables for credentials
  # In development, allow 'admin/admin' for convenience
  if Rails.env.development?
    username == "admin" && password == "admin"
  else
    # In production, check against environment variables
    ActiveSupport::SecurityUtils.secure_compare(
      username,
      ENV.fetch("SIDEKIQ_USERNAME", "admin")
    ) &&
    ActiveSupport::SecurityUtils.secure_compare(
      password,
      ENV.fetch("SIDEKIQ_PASSWORD", "changeme")
    )
  end
end
