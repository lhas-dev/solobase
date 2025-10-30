class CreateTelegramSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :telegram_sessions do |t|
      t.references :user, null: false, foreign_key: true
      t.string :state
      t.json :context
      t.datetime :expires_at

      t.timestamps
    end

    add_index :telegram_sessions, [:user_id, :state]
    add_index :telegram_sessions, :expires_at
  end
end
