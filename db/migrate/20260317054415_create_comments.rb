class CreateComments < ActiveRecord::Migration[8.1]
  def change
    create_table :comments, id: :uuid do |t|
      t.text :content
      t.boolean :is_public, default: true
      t.uuid :author_id

      t.references :ticket, null: false, foreign_key: true, type: :uuid

      t.timestamps
    end
  end
end
