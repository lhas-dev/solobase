module Telegram
  class ProcessMessageJob < ApplicationJob
    queue_as :default

    def perform(update_hash)
      update = ::Telegram::Bot::Types::Update.new(update_hash)
      parser = MessageParser.new(update)
      parsed_data = parser.parse

      # Find or identify user
      user = find_user_from_update(parsed_data)

      # Update last interaction timestamp
      user&.update_telegram_interaction!

      # Route the message
      if parsed_data[:is_command] && parsed_data[:message]
        CommandRouter.new(message: parsed_data[:message], user: user).route
      elsif parsed_data[:type] == :callback_query
        handle_callback_query(update.callback_query, user)
      else
        handle_regular_message(parsed_data, user)
      end

      # Log the message
      log_message(user, parsed_data) if user
    rescue StandardError => e
      Rails.logger.error("Message processing error: #{e.message}")
      Rails.logger.error(e.backtrace.join("\n"))
    end

    private

    def find_user_from_update(parsed_data)
      return nil unless parsed_data[:user_info]

      telegram_user_id = parsed_data[:user_info][:id]
      ConnectionService.find_user_by_telegram_id(telegram_user_id)
    end

    def handle_callback_query(callback_query, user)
      # Answer the callback query to remove loading state
      BotService.answer_callback_query(callback_query_id: callback_query.id)

      # Handle the callback data
      # This will be extended in future phases
      Rails.logger.info("Callback query received: #{callback_query.data}")
    end

    def handle_regular_message(parsed_data, user)
      return unless parsed_data[:message]

      chat_id = parsed_data[:chat_id]

      if user
        # User is connected
        BotService.send_message(
          chat_id: chat_id,
          text: "I received your message! Type /help to see available commands."
        )
      else
        # User is not connected
        BotService.send_message(
          chat_id: chat_id,
          text: "Please connect your account first by visiting the Solobase dashboard and clicking 'Connect Telegram'."
        )
      end
    end

    def log_message(user, parsed_data)
      return unless parsed_data[:message]

      message = parsed_data[:message]
      TelegramMessage.log_inbound(
        user: user,
        message_id: message.message_id,
        chat_id: message.chat.id,
        content: message.text || "[Non-text message]",
        message_type: determine_message_type(message),
        metadata: { raw_message: message.to_h }
      )
    rescue StandardError => e
      Rails.logger.error("Failed to log message: #{e.message}")
    end

    def determine_message_type(message)
      return "text" if message.text
      return "photo" if message.photo
      return "document" if message.document
      return "voice" if message.voice
      return "video" if message.video

      "unknown"
    end
  end
end
