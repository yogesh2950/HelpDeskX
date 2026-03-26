class CreateStates < ActiveRecord::Migration[8.1]
  def change
    create_table :states, id: :uuid do |t|
      t.string :name
      t.string :state_code, null: false

      t.timestamps
    end
  end
end
