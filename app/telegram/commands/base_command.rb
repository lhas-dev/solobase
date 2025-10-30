module Telegram
  module Commands
    class BaseCommand
      attr_reader :user, :message, :args

      def initialize(user:, message:, args: "")
        @user = user
        @message = message
        @args = args
      end

      def execute
        raise NotImplementedError, "#{self.class} must implement #execute"
      end

      protected

      # Send a text message
      def send_message(text, reply_markup: nil)
        BotService.send_message(
          chat_id: chat_id,
          text: text,
          reply_markup: reply_markup
        )
      end

      # Send a message with inline keyboard
      def send_message_with_keyboard(text, buttons)
        keyboard = ResponseBuilder.inline_keyboard(buttons)
        send_message(text, reply_markup: keyboard)
      end

      # Get chat ID from message
      def chat_id
        message.chat.id
      end

      # Get user info from message
      def telegram_user
        message.from
      end

      # Check if user is connected
      def user_connected?
        user&.telegram_connected?
      end

      # Require user to be connected
      def require_connection!
        return if user_connected?

        send_message(
          "⚠️ Please connect your Telegram account first.\n\n" \
          "Visit your Solobase dashboard and click 'Connect Telegram' to get started."
        )

        raise ConnectionRequired, "User must be connected to use this command"
      end

      # Format text helpers
      def bold(text)
        ResponseBuilder.bold(text)
      end

      def italic(text)
        ResponseBuilder.italic(text)
      end

      def code(text)
        ResponseBuilder.code(text)
      end

      def link(text, url)
        ResponseBuilder.link(text, url)
      end

      class ConnectionRequired < StandardError; end
    end
  end
end
