class CreateTickets < ActiveRecord::Migration[8.1]
  def change
    create_table :tickets, id: :uuid do |t|
      t.string :title
      t.string :description
      t.string :status, default: "open"
      t.integer :priority
      t.boolean :is_assigned, default: false
      t.boolean :is_approval_required, default: false

      t.references :user, type: :uuid, foreign_key: true
      t.uuid :created_by
      t.uuid :assigned_to

      t.timestamps
    end
  end
end