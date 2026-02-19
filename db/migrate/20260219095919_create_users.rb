class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :name
      t.string :password_digest
      t.string :mobile_no
      t.string :city
      t.string :email
      t.boolean :is_active
      t.string :role

      t.timestamps
    end
  end
end
