class RemoveIntegerIdFromUsers < ActiveRecord::Migration[8.1]
  def change
    remove_column :users, :integer_id, :integer 
    
  end
end
