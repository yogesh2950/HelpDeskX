class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users, id: :uuid, default:  'gen_random_uuid()' do |t|
      t.string :first_name, null: false
      t.string :last_name, null: false
      t.string :password_digest
      t.string :mobile_no
      t.string :city
      t.string :email
      t.boolean :is_active, default: true
      t.string :role, default: "user"

      t.timestamps
    end

    add_index :users, :email, unique: true
  end
end