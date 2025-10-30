module Telegram
  class BotService
    class << self
      def client
        @client ||= ::Telegram::Bot::Client.new(bot_token)
      end

      def bot_token
        ENV.fetch("TELEGRAM_BOT_TOKEN") do
          raise "TELEGRAM_BOT_TOKEN environment variable is not set"
        end
      end

      def bot_username
        ENV.fetch("TELEGRAM_BOT_USERNAME") do
          raise "TELEGRAM_BOT_USERNAME environment variable is not set"
        end
      end

      def webhook_secret
        ENV.fetch("TELEGRAM_WEBHOOK_SECRET") do
          raise "TELEGRAM_WEBHOOK_SECRET environment variable is not set"
        end
      end

      # Send a text message
      def send_message(chat_id:, text:, reply_markup: nil)
        client.api.send_message(
          chat_id: chat_id,
          text: text,
          parse_mode: "HTML",
          reply_markup: reply_markup
        )
      rescue StandardError => e
        Rails.logger.error("Telegram API error: #{e.message}")
        raise
      end

      # Send a message with keyboard
      def send_message_with_keyboard(chat_id:, text:, keyboard:)
        send_message(
          chat_id: chat_id,
          text: text,
          reply_markup: keyboard
        )
      end

      # Answer callback query
      def answer_callback_query(callback_query_id:, text: nil)
        client.api.answer_callback_query(
          callback_query_id: callback_query_id,
          text: text
        )
      rescue StandardError => e
        Rails.logger.error("Telegram API error: #{e.message}")
        raise
      end

      # Edit message text
      def edit_message_text(chat_id:, message_id:, text:, reply_markup: nil)
        client.api.edit_message_text(
          chat_id: chat_id,
          message_id: message_id,
          text: text,
          parse_mode: "HTML",
          reply_markup: reply_markup
        )
      rescue StandardError => e
        Rails.logger.error("Telegram API error: #{e.message}")
        raise
      end

      # Get bot information
      def bot_info
        @bot_info ||= client.api.get_me
      end

      # Set webhook
      def set_webhook(url:)
        client.api.set_webhook(
          url: url,
          secret_token: webhook_secret
        )
      end

      # Delete webhook
      def delete_webhook
        client.api.delete_webhook
      end

      # Get webhook info
      def webhook_info
        client.api.get_webhook_info
      end
    end
  end
end
