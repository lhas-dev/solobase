class TelegramSession < ApplicationRecord
  belongs_to :user

  # Validations
  validates :state, presence: true
  validates :user, presence: true

  # Scopes
  scope :active, -> { where("expires_at > ?", Time.current) }
  scope :expired, -> { where("expires_at <= ?", Time.current) }

  # Constants
  DEFAULT_EXPIRATION = 1.hour

  # Class methods
  def self.create_for_user(user:, state:, context: {}, expires_in: DEFAULT_EXPIRATION)
    create!(
      user: user,
      state: state,
      context: context,
      expires_at: expires_in.from_now
    )
  end

  def self.find_active_for_user(user:, state: nil)
    sessions = active.where(user: user)
    sessions = sessions.where(state: state) if state.present?
    sessions.order(created_at: :desc).first
  end

  # Instance methods
  def expired?
    expires_at <= Time.current
  end

  def active?
    !expired?
  end

  def update_context!(new_context)
    update!(context: context.merge(new_context))
  end

  def extend_expiration!(duration = DEFAULT_EXPIRATION)
    update!(expires_at: duration.from_now)
  end

  def clear!
    destroy
  end
end
