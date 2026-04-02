class AddColumnBreachTimeToTickets < ActiveRecord::Migration[8.1]
  def change
    add_column :tickets, :breach_time, :boolean
    add_column :tickets, :within_time, :boolean
  end
end
