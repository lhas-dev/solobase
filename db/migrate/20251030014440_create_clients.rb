class CreateClients < ActiveRecord::Migration[8.1]
  def change
    create_table :clients do |t|
      t.string :name
      t.string :email
      t.decimal :default_amount_for_invoices
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
