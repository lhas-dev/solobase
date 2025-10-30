module Telegram
  module Commands
    class HelpCommand < BaseCommand
      def execute
        if user_connected?
          show_help_for_connected_user
        else
          show_help_for_guest
        end
      end

      private

      def show_help_for_connected_user
        text = <<~TEXT
          📚 #{bold('Available Commands')}

          #{bold('Getting Started')}
          /start - Start the bot and see the main menu
          /help - Show this help message

          #{bold('Account')}
          /status - Check your connection status
          /disconnect - Disconnect your Telegram account

          #{bold('Quick Info')}
          More features coming soon! Stay tuned.

          #{italic('Need assistance?')}
          Visit https://solobase.app/help or contact support.
        TEXT

        send_message(text)
      end

      def show_help_for_guest
        text = <<~TEXT
          📚 #{bold('Welcome to Solobase Bot')}

          To use this bot, you need to connect your Telegram account first.

          #{bold('How to Connect')}
          1. Visit your Solobase dashboard
          2. Click on 'Connect Telegram'
          3. Click on the generated link
          4. Start using the bot!

          #{bold('Available Commands (Before Connection)')}
          /start - Start the bot and connection process
          /help - Show this help message

          #{italic('Need help?')}
          Visit https://solobase.app/help
        TEXT

        send_message(text)
      end
    end
  end
end
