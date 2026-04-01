class AddColumnBreachTimeToTickets < ActiveRecord::Migration[8.1]
  def change
    add_column :tickets, :breach_time, :integer
    add_column :tickets, :within_time, :integer
  end
end
