# json.array! @users, partial: "users/user", as: :user
# json.partial! "users/user", user: @user

if @users.present?
  json.total_count @users.count
  json.users do
    json.array! @users, partial: "users/user", as: :user
  end
else
  json.status true
  json.total_count 0
  json.users []
end