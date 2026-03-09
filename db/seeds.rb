# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# all_users = User.all
# arr = []
# email = all_users.each do |user|
#   first_name, last_name = user.email.split("@")
#   user.update_columns(first_name: first_name, last_name: last_name)
# end
# puts email
# email.each do |email|


puts "sending admin seed"

user_admin = User.find_or_create_by(email:"sagar@gmail.com") do |user|
  user.first_name = "sagar"
  user.last_name ="gaikwad"
  user.email = "sagar@gmail.com"
  user.password = "Sagar@123"
  user.password_confirmation ="Sagar@123"
  user.mobile_no = "0000000000"
  user.city = "mumbai"
  user.role = "admin"
 
end
puts "admin created seed: #{user_admin.email}"




puts "sendig agent seed"
agent_seed = User.find_or_create_by(email:"suraj@gmail.com") do |user|
  user.first_name = "suraj"
  user.last_name ="gaikwad"
  user.email = "suraj@gmail.com"
  user.password = "Suraj@123"
  user.password_confirmation ="Suraj@123"
  user.mobile_no = "1111111111"
  user.city = "pune"
  user.role = "agent"
end
puts "created agent user:#{agent_seed.email}"

puts "sedding user seed"
user_seed = User.find_or_create_by(email:"sahil@gmail.com") do |user|
  user.first_name = "sahil"
  user.last_name ="gaikwad"
  user.email = "sahil@gmail.com"
  user.password = "Suraj@123"
  user.password_confirmation ="Suraj@123"
  user.mobile_no = "2222222222"
  user.city = "pune"
  user.role = "user"
end

puts "created user:#{user_seed.email}"
puts "users seeds created successfully"
pp "=========================================================="





puts "ticket created seed"
Ticket.find_or_create_by(title:"screen", description: "screen is not working", user_id: 2, status:"open", priority:"high")
puts "ticket created seed: 3"








