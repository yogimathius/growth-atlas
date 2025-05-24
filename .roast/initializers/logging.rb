# Roast logging configuration for Growth Atlas
require 'logger'

# Set up custom logging for Roast workflows
Roast.configure do |config|
  config.logger = Logger.new(Rails.root.join('log', 'roast.log'))
  config.logger.level = Rails.env.production? ? Logger::WARN : Logger::DEBUG
  config.logger.formatter = proc do |severity, datetime, progname, msg|
    "[#{datetime}] #{severity} [Roast] #{msg}\n"
  end
end

# Subscribe to Roast notifications for monitoring
ActiveSupport::Notifications.subscribe("roast.workflow.start") do |*args|
  event = ActiveSupport::Notifications::Event.new(*args)
  Rails.logger.info "Starting Roast workflow: #{event.payload[:workflow_name]}"
end

ActiveSupport::Notifications.subscribe("roast.workflow.complete") do |*args|
  event = ActiveSupport::Notifications::Event.new(*args)
  duration = event.duration.round(2)
  Rails.logger.info "Completed Roast workflow: #{event.payload[:workflow_name]} in #{duration}ms"
end

ActiveSupport::Notifications.subscribe("roast.workflow.error") do |*args|
  event = ActiveSupport::Notifications::Event.new(*args)
  Rails.logger.error "Roast workflow error: #{event.payload[:workflow_name]} - #{event.payload[:error]}"
end
