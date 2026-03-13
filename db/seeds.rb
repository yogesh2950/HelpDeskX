# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end



# When changing migration from full_name to first_name, last_name used this logic
# taken email-> split into 2 parts first part considered as first_name and 2nd part considered as last_name
# update_columns = use this very carefully as it doesn't check any model level validations.

# all_users = User.all
# arr = []
# email = all_users.each do |user|
#   first_name, last_name = user.email.split("@")
#   user.update_columns(first_name: first_name, last_name: last_name)
# end

# puts email
# email.each do |email|


# puts "sending admin seed"

# user_admin = User.find_or_create_by(email:"sagar@gmail.com") do |user|
#   user.first_name = "sagar"
#   user.last_name ="gaikwad"
#   user.email = "sagar@gmail.com"
#   user.password = "Sagar@123"
#   user.password_confirmation ="Sagar@123"
#   user.mobile_no = "0000000000"
#   user.city = "mumbai"
#   user.role = "admin"
 
# end
# puts "admin created seed: #{user_admin.email}"




# puts "sendig agent seed"
# agent_seed = User.find_or_create_by(email:"suraj@gmail.com") do |user|
#   user.first_name = "suraj"
#   user.last_name ="gaikwad"
#   user.email = "suraj@gmail.com"
#   user.password = "Suraj@123"
#   user.password_confirmation ="Suraj@123"
#   user.mobile_no = "1111111111"
#   user.city = "pune"
#   user.role = "agent"
# end
# puts "created agent user:#{agent_seed.email}"

# puts "sedding user seed"
# user_seed = User.find_or_create_by(email:"sahil@gmail.com") do |user|
#   user.first_name = "sahil"
#   user.last_name ="gaikwad"
#   user.email = "sahil@gmail.com"
#   user.password = "Suraj@123"
#   user.password_confirmation ="Suraj@123"
#   user.mobile_no = "2222222222"
#   user.city = "pune"
#   user.role = "user"
# end

# puts "created user:#{user_seed.email}"
# puts "users seeds created successfully"
# pp "=========================================================="





# puts "ticket created seed"
# Ticket.find_or_create_by(title:"screen", description: "screen is not working", user_id: 2, status:"open", priority:"high")
# puts "ticket created seed: 3"








# Storing users with different roles
puts "Seeding users..."
# Find or create a user by email, setting other attributes inside the block
User.find_or_create_by(email: 'admin@gmail.com') do |user|
  user.first_name = 'Admin'
  user.last_name = "admin"
  user.password = 'admin'
  user.password_confirmation = "admin"
  user.city = "Mumbai"
  user.mobile_no = "9876543210"
  user.role = "admin"
end

User.find_or_create_by(email: 'agent@gmail.com') do |user|
  user.first_name = 'Agent'
  user.last_name = "agent"
  user.password = 'agent'
  user.password_confirmation = "agent"
  user.city = "Pune"
  user.mobile_no = "9876543201"
  user.role = "agent"
end

User.find_or_create_by(email: 'user@gmail.com') do |user|
  user.first_name = 'User'
  user.last_name = "user"
  user.password = 'user'
  user.password_confirmation = "user"
  user.city = "Pune"
  user.mobile_no = "9876543012"
  user.role = "user"
end

puts "Seeding Done!"

# Storing data for tickets
puts "Seeding tickets..."

Ticket.create(title: "Controller had issue", description: "User Controller had some issues fix it", priority: 1, user_id: "08bc9719-a155-424f-aaee-dcc7c766bef3", created_by: "08bc9719-a155-424f-aaee-dcc7c766bef3")
Ticket.create(title: "Model had issue", description: "User Model had some issues fix it", priority: 1, is_approval_required: true, user_id: "08bc9719-a155-424f-aaee-dcc7c766bef3", created_by: "08bc9719-a155-424f-aaee-dcc7c766bef3")


puts "Seeding Done!"
