class AddRejectionMessageToTickets < ActiveRecord::Migration[8.1]
  def change
    add_column :tickets, :rejection_message, :text
    add_column :tickets, :first_response_at, :integer
    add_column :tickets, :resolved_at, :integer
    add_column :tickets, :sla_expires_at, :integer
  end
end
