class CreateOtps < ActiveRecord::Migration[8.1]
  def change
    create_table :otps do |t|
      t.integer :otp
      t.datetime :timestamp
      # t.uuid :user_id
      t.references :user, type: :uuid, null: false, foreign_key: true
      t.timestamps
    end
  end
end
