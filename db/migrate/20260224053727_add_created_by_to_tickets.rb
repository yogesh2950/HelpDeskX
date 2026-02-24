class AddCreatedByToTickets < ActiveRecord::Migration[8.1]
  def change
    add_column :tickets, :created_by, :integer
    add_column :tickets, :assigned_to, :integer
  end
end
