class CreateSlaPolicies < ActiveRecord::Migration[8.1]
  def change
    create_table :sla_policies, id: :uuid do |t|
      t.integer :priority
      t.datetime :response_time
      t.datetime :resolution_time

      t.timestamps
    end
  end
end
