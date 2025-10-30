module Telegram
  module Commands
    class StartCommand < BaseCommand
      def execute
        # Check if this is a deep link with verification token
        if args.present?
          handle_connection_flow
        elsif user_connected?
          show_welcome_back_message
        else
          show_connection_instructions
        end
      end

      private

      def handle_connection_flow
        token = args.strip

        result = ConnectionService.handle_start_with_token(
          telegram_user_id: telegram_user.id,
          chat_id: chat_id,
          username: telegram_user.username,
          token: token
        )

        if result[:success]
          show_connection_success_message
        else
          show_connection_error_message(result[:error])
        end
      end

      def show_connection_success_message
        keyboard = Keyboards::MainMenuKeyboard.markup

        text = <<~TEXT
          ✅ #{bold('Account Connected Successfully!')}

          Welcome to Solobase! Your Telegram account is now linked.

          #{italic('What you can do now:')}
          • View your dashboard and business overview
          • Receive notifications about invoices and clients
          • Manage your business on the go

          Use the menu below or type /help to see all available commands.
        TEXT

        send_message(text, reply_markup: keyboard)
      end

      def show_connection_error_message(error)
        text = <<~TEXT
          ❌ #{bold('Connection Failed')}

          #{error}

          Please try the following:
          1. Visit your Solobase dashboard
          2. Click on 'Connect Telegram'
          3. Click on the generated link

          If you continue to have issues, please contact support.
        TEXT

        send_message(text)
      end

      def show_welcome_back_message
        keyboard = Keyboards::MainMenuKeyboard.markup

        text = <<~TEXT
          👋 #{bold('Welcome back!')}

          Your account is connected and ready to use.

          Use the menu below or type /help to see available commands.
        TEXT

        send_message(text, reply_markup: keyboard)
      end

      def show_connection_instructions
        text = <<~TEXT
          👋 #{bold('Welcome to Solobase!')}

          To use this bot, you need to connect your Telegram account.

          #{bold('How to connect:')}
          1. Visit your Solobase dashboard
          2. Click on #{bold('Connect Telegram')}
          3. Click on the generated link
          4. You'll be redirected here automatically

          Once connected, you'll be able to:
          • View your business dashboard
          • Receive notifications about invoices
          • Manage clients on the go
          • And much more!

          #{italic('Need help?')} Visit https://solobase.app/help
        TEXT

        send_message(text)
      end
    end
  end
end
