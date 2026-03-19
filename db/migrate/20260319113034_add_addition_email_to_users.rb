class AddAdditionEmailToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :additional_email, :string
  end
end
