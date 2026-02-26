# json.extract! user, :id, :created_at, :updated_at
# json.url user_url(user, format: :json)

json.user_id user.id
json.user_name user.first_name
json.user_email user.email
json.mobile_no user.mobile_no
json.role user.role
json.is_active user.is_active
json.city user.city