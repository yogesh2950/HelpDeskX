class AddNotNullToAdditionalEmail < ActiveRecord::Migration[8.1]
  def change
    change_column_null :users, :additional_email, false
  end
end
