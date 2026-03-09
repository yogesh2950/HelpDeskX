class AddNotNullToIsActive < ActiveRecord::Migration[8.1]
  def change
    change_column_null :users, :is_active, false
    change_column_null :tickets, :is_approval_required, false
    change_column_null :tickets, :is_assigned, false
  end
end
