class CreateTelegramMessages < ActiveRecord::Migration[8.1]
  def change
    create_table :telegram_messages do |t|
      t.references :user, null: false, foreign_key: true
      t.bigint :message_id
      t.bigint :chat_id
      t.string :direction
      t.text :content
      t.string :message_type
      t.json :metadata
      t.datetime :sent_at

      t.timestamps
    end

    add_index :telegram_messages, :message_id
    add_index :telegram_messages, :chat_id
    add_index :telegram_messages, [:user_id, :sent_at]
  end
end
