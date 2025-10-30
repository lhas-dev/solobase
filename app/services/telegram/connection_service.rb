module Telegram
  class ConnectionService
    attr_reader :user

    def initialize(user)
      @user = user
    end

    # Generate deep link for user to connect their Telegram account
    def generate_connection_link
      token = user.generate_telegram_verification_token!
      bot_username = BotService.bot_username

      # Deep link format: https://t.me/botname?start=token
      "https://t.me/#{bot_username}?start=#{token}"
    end

    # Verify and connect Telegram account
    def verify_and_connect(telegram_user_id:, chat_id:, username:, token:)
      # Find user by verification token
      user = User.find_by(telegram_verification_token: token)

      return { success: false, error: "Invalid or expired token" } unless user
      return { success: false, error: "Token expired" } if user.telegram_link_expired?

      # Check if Telegram account is already connected to another user
      existing_user = User.find_by(telegram_user_id: telegram_user_id)
      if existing_user && existing_user.id != user.id
        return {
          success: false,
          error: "This Telegram account is already connected to another user"
        }
      end

      # Connect the accounts
      user.connect_telegram!(
        telegram_user_id: telegram_user_id,
        chat_id: chat_id,
        username: username
      )

      { success: true, user: user }
    rescue StandardError => e
      Rails.logger.error("Connection error: #{e.message}")
      { success: false, error: "Connection failed" }
    end

    # Disconnect Telegram account
    def disconnect
      user.disconnect_telegram!
      { success: true }
    rescue StandardError => e
      Rails.logger.error("Disconnection error: #{e.message}")
      { success: false, error: "Disconnection failed" }
    end

    # Check connection status
    def connection_status
      {
        connected: user.telegram_connected?,
        telegram_username: user.telegram_username,
        connected_at: user.telegram_connected_at,
        last_interaction: user.telegram_last_interaction_at
      }
    end

    # Send connection confirmation message
    def send_connection_confirmation
      return unless user.telegram_connected?

      BotService.send_message(
        chat_id: user.telegram_chat_id,
        text: connection_success_message
      )
    rescue StandardError => e
      Rails.logger.error("Failed to send confirmation: #{e.message}")
    end

    private

    def connection_success_message
      <<~TEXT
        ✅ <b>Account Connected Successfully!</b>

        Your Telegram account is now connected to Solobase.

        You can now:
        • Receive notifications about invoices and clients
        • Quick access to your dashboard
        • Manage your business on the go

        Type /help to see available commands.
      TEXT
    end

    class << self
      # Find user by Telegram ID
      def find_user_by_telegram_id(telegram_user_id)
        User.find_by(telegram_user_id: telegram_user_id)
      end

      # Handle /start command with token
      def handle_start_with_token(telegram_user_id:, chat_id:, username:, token:)
        new(nil).verify_and_connect(
          telegram_user_id: telegram_user_id,
          chat_id: chat_id,
          username: username,
          token: token
        )
      end
    end
  end
end
