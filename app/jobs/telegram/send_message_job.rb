module Telegram
  class SendMessageJob < ApplicationJob
    queue_as :default

    # Rate limiting: max 30 messages per second per bot
    MAX_RETRIES = 3
    RETRY_DELAY = 1.second

    def perform(user_id:, text:, reply_markup: nil, retry_count: 0)
      user = User.find(user_id)

      unless user.telegram_connected?
        Rails.logger.warn("Cannot send message to user #{user_id}: Telegram not connected")
        return
      end

      result = BotService.send_message(
        chat_id: user.telegram_chat_id,
        text: text,
        reply_markup: reply_markup
      )

      # Log the outbound message
      log_outbound_message(user, result, text)
    rescue ::Telegram::Bot::Exceptions::ResponseError => e
      handle_telegram_error(e, user_id, text, reply_markup, retry_count)
    rescue StandardError => e
      Rails.logger.error("Failed to send Telegram message: #{e.message}")
      Rails.logger.error(e.backtrace.join("\n"))
    end

    private

    def handle_telegram_error(error, user_id, text, reply_markup, retry_count)
      case error.error_code
      when 429 # Too Many Requests
        retry_after = error.parameters&.dig("retry_after") || 1
        Rails.logger.warn("Rate limited. Retrying after #{retry_after} seconds")
        self.class.set(wait: retry_after.seconds).perform_later(
          user_id: user_id,
          text: text,
          reply_markup: reply_markup,
          retry_count: retry_count + 1
        )
      when 403 # Forbidden (user blocked bot)
        Rails.logger.warn("User #{user_id} has blocked the bot")
        # Optionally disconnect the user's Telegram account
      when 400 # Bad Request
        Rails.logger.error("Bad request: #{error.message}")
      else
        if retry_count < MAX_RETRIES
          Rails.logger.warn("Telegram API error. Retrying... (#{retry_count + 1}/#{MAX_RETRIES})")
          self.class.set(wait: RETRY_DELAY * (retry_count + 1)).perform_later(
            user_id: user_id,
            text: text,
            reply_markup: reply_markup,
            retry_count: retry_count + 1
          )
        else
          Rails.logger.error("Failed to send message after #{MAX_RETRIES} retries: #{error.message}")
        end
      end
    end

    def log_outbound_message(user, result, text)
      TelegramMessage.log_outbound(
        user: user,
        message_id: result["result"]["message_id"],
        chat_id: result["result"]["chat"]["id"],
        content: text,
        message_type: "text",
        metadata: { result: result }
      )
    rescue StandardError => e
      Rails.logger.error("Failed to log outbound message: #{e.message}")
    end
  end
end
