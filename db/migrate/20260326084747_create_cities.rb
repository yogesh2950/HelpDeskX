class CreateCities < ActiveRecord::Migration[8.1]
  def change
    create_table :cities, id: :uuid do |t|
      t.string :name
      t.integer :district_code, null: false
      t.references :state, null: false, foreign_key: true, type: :uuid

      t.timestamps
    end
  end
end
