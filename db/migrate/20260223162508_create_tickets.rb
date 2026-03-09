class CreateTickets < ActiveRecord::Migration[8.1]
  def change
    create_table :tickets, id: :uuid, default: 'gen_random_uuid()' do |t|
      t.string :title
      t.string :description
      t.string :status, default: "open"
      t.integer :priority
      t.boolean :is_assigned, default: false
      t.boolean :is_approval_required, default: false

      t.references :user, type: :uuid, null: false, foreign_key: true

      t.timestamps
    end
  end
end