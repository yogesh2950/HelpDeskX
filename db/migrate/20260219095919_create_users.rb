class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users, id: :uuid, default:'gen_random_uuid()'do |t|
      t.string :name
      t.string :password_digest
      t.string :mobile_no
      t.string :city
      t.string :email, uniqueness: true
      t.boolean :is_active, default: true
      t.string :role, default: "user"

      t.timestamps
    end
  end
end
