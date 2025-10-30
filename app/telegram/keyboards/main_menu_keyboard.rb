module Telegram
  module Keyboards
    class MainMenuKeyboard
      def self.markup
        buttons = [
          [
            { text: "📊 Dashboard", callback_data: "menu:dashboard" },
            { text: "📋 Invoices", callback_data: "menu:invoices" }
          ],
          [
            { text: "👥 Clients", callback_data: "menu:clients" },
            { text: "⚙️ Settings", callback_data: "menu:settings" }
          ],
          [
            { text: "❓ Help", callback_data: "menu:help" }
          ]
        ]

        ResponseBuilder.menu_keyboard(buttons)
      end

      def self.back_button
        [[
          { text: "⬅️ Back to Menu", callback_data: "menu:main" }
        ]]
      end
    end
  end
end
