class AddUniqueIndexToStateCode < ActiveRecord::Migration[8.1]
  def change
    add_index :states, :state_code, unique: true
  end
end
