class AddStateRefToUsers < ActiveRecord::Migration[8.1]
  def change
    add_reference :users, :state, foreign_key: true, type: :uuid
    add_reference :users, :city, foreign_key: true, type: :uuid
  end
end
