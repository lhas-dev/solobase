# Telegram Bot Configuration
# This initializer sets up the Telegram bot client and validates configuration

Rails.application.config.after_initialize do
  # Validate that required environment variables are set in production
  if Rails.env.production?
    required_vars = %w[
      TELEGRAM_BOT_TOKEN
      TELEGRAM_BOT_USERNAME
      TELEGRAM_WEBHOOK_SECRET
    ]

    missing_vars = required_vars.reject { |var| ENV[var].present? }

    if missing_vars.any?
      Rails.logger.warn("Missing Telegram environment variables: #{missing_vars.join(', ')}")
    end
  end

  # Log bot initialization (only if token is present)
  if ENV["TELEGRAM_BOT_TOKEN"].present?
    begin
      bot_info = Telegram::BotService.bot_info
      Rails.logger.info("Telegram bot initialized: @#{bot_info['username']}")
    rescue StandardError => e
      Rails.logger.error("Failed to initialize Telegram bot: #{e.message}")
    end
  end
end
