class AddCreatedByToTickets < ActiveRecord::Migration[8.1]
  def change
    add_column :tickets, :created_by, :uuid
    add_column :tickets, :assigned_to, :uuid

    add_foreign_key :tickets, :users, column: :created_by
    add_foreign_key :tickets, :users, column: :assigned_to
  end
end