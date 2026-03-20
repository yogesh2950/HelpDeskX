class AddNotNullToContent < ActiveRecord::Migration[8.1]
  def change
    change_column_null :comments, :content, false
    change_column_null :comments, :author_id, false
  end
end
