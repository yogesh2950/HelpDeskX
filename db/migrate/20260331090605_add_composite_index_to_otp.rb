class AddCompositeIndexToOtp < ActiveRecord::Migration[8.1]
  def change
    add_index :otps, [:otp, :user_id], unique: true
  end
end
