class CreateInvoices < ActiveRecord::Migration[8.1]
  def change
    create_table :invoices do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title
      t.decimal :amount
      t.string :status
      t.date :due_date

      t.timestamps
    end
  end
end
