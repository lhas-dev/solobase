class AddTelegramToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :telegram_user_id, :bigint
    add_index :users, :telegram_user_id
    add_column :users, :telegram_chat_id, :bigint
    add_column :users, :telegram_username, :string
    add_column :users, :telegram_connected_at, :datetime
    add_column :users, :telegram_last_interaction_at, :datetime
    add_column :users, :telegram_verification_token, :string
    add_index :users, :telegram_verification_token
    add_column :users, :telegram_verified_at, :datetime
  end
end
