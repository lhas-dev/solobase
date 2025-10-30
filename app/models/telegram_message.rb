class TelegramMessage < ApplicationRecord
  belongs_to :user

  # Validations
  validates :direction, presence: true, inclusion: { in: %w[inbound outbound] }
  validates :message_type, presence: true
  validates :user, presence: true

  # Scopes
  scope :inbound, -> { where(direction: "inbound") }
  scope :outbound, -> { where(direction: "outbound") }
  scope :recent, -> { order(sent_at: :desc) }
  scope :for_chat, ->(chat_id) { where(chat_id: chat_id) }

  # Methods
  def inbound?
    direction == "inbound"
  end

  def outbound?
    direction == "outbound"
  end

  def self.log_inbound(user:, message_id:, chat_id:, content:, message_type:, metadata: {})
    create!(
      user: user,
      message_id: message_id,
      chat_id: chat_id,
      direction: "inbound",
      content: content,
      message_type: message_type,
      metadata: metadata,
      sent_at: Time.current
    )
  end

  def self.log_outbound(user:, message_id:, chat_id:, content:, message_type:, metadata: {})
    create!(
      user: user,
      message_id: message_id,
      chat_id: chat_id,
      direction: "outbound",
      content: content,
      message_type: message_type,
      metadata: metadata,
      sent_at: Time.current
    )
  end
end
