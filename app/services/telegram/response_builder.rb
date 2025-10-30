module Telegram
  class ResponseBuilder
    # Build an inline keyboard
    def self.inline_keyboard(buttons)
      ::Telegram::Bot::Types::InlineKeyboardMarkup.new(
        inline_keyboard: buttons
      )
    end

    # Build a single inline button
    def self.inline_button(text:, callback_data: nil, url: nil)
      if callback_data
        ::Telegram::Bot::Types::InlineKeyboardButton.new(
          text: text,
          callback_data: callback_data
        )
      elsif url
        ::Telegram::Bot::Types::InlineKeyboardButton.new(
          text: text,
          url: url
        )
      else
        raise ArgumentError, "Either callback_data or url must be provided"
      end
    end

    # Build a reply keyboard
    def self.reply_keyboard(buttons, resize: true, one_time: false)
      ::Telegram::Bot::Types::ReplyKeyboardMarkup.new(
        keyboard: buttons,
        resize_keyboard: resize,
        one_time_keyboard: one_time
      )
    end

    # Build a reply button
    def self.reply_button(text)
      ::Telegram::Bot::Types::KeyboardButton.new(text: text)
    end

    # Remove keyboard
    def self.remove_keyboard
      ::Telegram::Bot::Types::ReplyKeyboardRemove.new(remove_keyboard: true)
    end

    # Build a common menu keyboard with rows of buttons
    def self.menu_keyboard(button_rows)
      inline_keyboard_rows = button_rows.map do |row|
        row.map { |btn| inline_button(text: btn[:text], callback_data: btn[:callback_data]) }
      end

      inline_keyboard(inline_keyboard_rows)
    end

    # Format text with HTML
    def self.format_html(text)
      text
        .gsub("&", "&amp;")
        .gsub("<", "&lt;")
        .gsub(">", "&gt;")
    end

    # Bold text
    def self.bold(text)
      "<b>#{format_html(text)}</b>"
    end

    # Italic text
    def self.italic(text)
      "<i>#{format_html(text)}</i>"
    end

    # Code text
    def self.code(text)
      "<code>#{format_html(text)}</code>"
    end

    # Link
    def self.link(text, url)
      "<a href=\"#{url}\">#{format_html(text)}</a>"
    end
  end
end
