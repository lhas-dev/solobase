module Telegram
  class CommandRouter
    attr_reader :message, :user

    def initialize(message:, user:)
      @message = message
      @user = user
    end

    def route
      command_text = extract_command
      command_args = extract_args

      command_class = find_command_class(command_text)

      if command_class
        command_class.new(user: user, message: message, args: command_args).execute
      else
        handle_unknown_command
      end
    end

    private

    def extract_command
      text = message.text.to_s.strip
      # Remove bot username if present (/command@botname)
      text = text.split("@").first if text.include?("@")
      # Extract command (first word starting with /)
      text.split.first&.downcase || ""
    end

    def extract_args
      text = message.text.to_s.strip
      parts = text.split
      parts.size > 1 ? parts[1..].join(" ") : ""
    end

    def find_command_class(command_text)
      command_name = command_text.gsub("/", "")
      return nil if command_name.blank?

      class_name = "#{command_name.camelize}Command"

      # Try to find the command class
      begin
        "Telegram::Commands::#{class_name}".constantize
      rescue NameError
        nil
      end
    end

    def handle_unknown_command
      BotService.send_message(
        chat_id: message.chat.id,
        text: "Sorry, I don't recognize that command. Type /help to see available commands."
      )
    end
  end
end
