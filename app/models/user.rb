class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :invoices, dependent: :destroy
  has_many :clients, dependent: :destroy
  has_many :telegram_messages, dependent: :destroy
  has_many :telegram_sessions, dependent: :destroy

  # Telegram connection methods
  def telegram_connected?
    telegram_user_id.present? && telegram_verified_at.present?
  end

  def telegram_link_expired?
    return false if telegram_verification_token.blank?
    return false if telegram_connected_at.blank?

    # Links expire after 24 hours
    telegram_connected_at < 24.hours.ago
  end

  def generate_telegram_verification_token!
    self.telegram_verification_token = SecureRandom.urlsafe_base64(32)
    save!
    telegram_verification_token
  end

  def connect_telegram!(telegram_user_id:, chat_id:, username: nil)
    update!(
      telegram_user_id: telegram_user_id,
      telegram_chat_id: chat_id,
      telegram_username: username,
      telegram_connected_at: Time.current,
      telegram_verified_at: Time.current,
      telegram_verification_token: nil
    )
  end

  def disconnect_telegram!
    update!(
      telegram_user_id: nil,
      telegram_chat_id: nil,
      telegram_username: nil,
      telegram_connected_at: nil,
      telegram_verified_at: nil,
      telegram_verification_token: nil
    )
  end

  def update_telegram_interaction!
    update_column(:telegram_last_interaction_at, Time.current)
  end
end
