class AddColumnBreachTimeToTickets < ActiveRecord::Migration[8.1]
  def change
    add_column :tickets, :within_time_diff, :integer
    add_column :tickets, :breach_time_diff, :integer
    add_column :tickets, :is_within_time, :boolean
  end
end
