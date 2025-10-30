module Telegram
  class UpdateUserConnectionJob < ApplicationJob
    queue_as :default

    def perform(user_id)
      user = User.find(user_id)

      return unless user.telegram_connected?

      # Update the connection timestamp
      user.update_telegram_interaction!

      Rails.logger.info("Updated Telegram connection for user #{user_id}")
    rescue ActiveRecord::RecordNotFound
      Rails.logger.error("User #{user_id} not found")
    rescue StandardError => e
      Rails.logger.error("Failed to update user connection: #{e.message}")
      Rails.logger.error(e.backtrace.join("\n"))
    end
  end
end
