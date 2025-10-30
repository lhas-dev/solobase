json.extract! invoice, :id, :user_id, :title, :amount, :status, :due_date, :created_at, :updated_at
json.url invoice_url(invoice, format: :json)
