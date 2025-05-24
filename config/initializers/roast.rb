# typed: true
# Roast configuration and tool loading

if defined?(Roast)
  # Load our custom tools
  load Rails.root.join('.roast/initializers/tools/growth_atlas_tools.rb')

  # Configure Roast
  Roast.configure do |config|
    config.logger = Rails.logger
  end
end
