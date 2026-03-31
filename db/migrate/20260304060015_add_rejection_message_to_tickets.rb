class AddRejectionMessageToTickets < ActiveRecord::Migration[8.1]
  def change
    add_column :tickets, :rejection_message, :text
    add_column :tickets, :first_response_at, :datetime
    add_column :tickets, :resolved_at, :datetime
    add_column :tickets, :sla_expires_at, :datetime
  end
end
