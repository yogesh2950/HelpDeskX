require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module HelpDeskX
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.1

    config.active_job.queue_adapter = :good_job

    config.good_job.enable_cron = true
    config.good_job.cron = {
      frequent_task: {
        # This cron expression means "at every 15th minute" (e.g., :00, :15, :30, :45)
        cron: "*/15 * * * *",
        class: "DeleteOtpFifteenMinJob", # Reference the job class as a string
        # Optional: Add description and other ActiveJob properties (like priority)
        description: "Enqueues DeleteOtpFifteenMinJob every 15 minutes",
        # set: { priority: -10 }
      }
    } 
    
    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"   # UTC
    config.time_zone = 'Kolkata'                        # IST
    # config.eager_load_paths << Rails.root.join("extras")

    config.generators do |g|
     g.orm :active_record, primary_key_type: :uuid
    end

    # Only loads a smaller set of middleware suitable for API only apps.
    # Middleware like session, flash, cookies can be added back manually.
    # Skip views, helpers and assets when generating a new resource.
    config.api_only = true
  end
end
