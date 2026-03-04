class AddRejectionMessageToTickets < ActiveRecord::Migration[8.1]
  def change
    add_column :tickets, :rejection_message, :text 
  end
end
