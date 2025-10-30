class Client < ApplicationRecord
  belongs_to :user

  validates :name, presence: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :default_amount_for_invoices, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
end
