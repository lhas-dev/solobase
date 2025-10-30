module Telegram
  class MessageParser
    attr_reader :update

    def initialize(update)
      @update = update
    end

    def parse
      {
        type: message_type,
        message: extract_message,
        chat_id: extract_chat_id,
        user_info: extract_user_info,
        is_command: command?,
        callback_data: extract_callback_data
      }
    end

    def message_type
      return :callback_query if update.callback_query
      return :message if update.message
      return :edited_message if update.edited_message

      :unknown
    end

    def command?
      return false unless update.message

      text = update.message.text.to_s
      text.start_with?("/")
    end

    def extract_message
      case message_type
      when :message
        update.message
      when :edited_message
        update.edited_message
      when :callback_query
        update.callback_query.message
      else
        nil
      end
    end

    def extract_chat_id
      message = extract_message
      return nil unless message

      message.chat&.id
    end

    def extract_user_info
      telegram_user = case message_type
      when :callback_query
        update.callback_query.from
      when :message, :edited_message
        extract_message&.from
      else
        nil
      end

      return nil unless telegram_user

      {
        id: telegram_user.id,
        username: telegram_user.username,
        first_name: telegram_user.first_name,
        last_name: telegram_user.last_name,
        language_code: telegram_user.language_code
      }
    end

    def extract_callback_data
      return nil unless update.callback_query

      update.callback_query.data
    end

    def extract_text
      message = extract_message
      return nil unless message

      message.text
    end

    # Check if the update is from a private chat
    def private_chat?
      message = extract_message
      return false unless message

      message.chat&.type == "private"
    end

    # Check if the update is from a group chat
    def group_chat?
      message = extract_message
      return false unless message

      %w[group supergroup].include?(message.chat&.type)
    end
  end
end
