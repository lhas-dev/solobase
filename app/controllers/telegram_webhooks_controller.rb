class TelegramWebhooksController < ApplicationController
  skip_before_action :verify_authenticity_token
  before_action :verify_telegram_signature

  def create
    update = parse_update

    # Queue the message processing job
    Telegram::ProcessMessageJob.perform_later(update.to_h.deep_stringify_keys)

    head :ok
  rescue StandardError => e
    Rails.logger.error("Webhook processing error: #{e.message}")
    Rails.logger.error(e.backtrace.join("\n"))
    head :ok # Always return 200 to prevent Telegram from retrying
  end

  private

  def parse_update
    ::Telegram::Bot::Types::Update.new(webhook_params.to_h)
  end

  def webhook_params
    params.permit!
  end

  def verify_telegram_signature
    provided_token = request.headers["X-Telegram-Bot-Api-Secret-Token"]
    expected_token = Telegram::BotService.webhook_secret

    unless ActiveSupport::SecurityUtils.secure_compare(provided_token.to_s, expected_token.to_s)
      Rails.logger.warn("Invalid Telegram webhook signature")
      head :forbidden
    end
  rescue StandardError => e
    Rails.logger.error("Signature verification error: #{e.message}")
    head :forbidden
  end
end
