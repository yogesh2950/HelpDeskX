# json.extract! user, :id, :created_at, :updated_at
# json.url user_url(user, format: :json)

json.user_id user.id
json.full_name user.first_name.to_s.concat(" ", user.last_name.to_s)
json.user_email user.email
json.mobile_no user.mobile_no
json.role user.role
json.is_active user.is_active
json.city user.city
# json.state user.state
json.additional_email user.additional_email
json.created_at user.created_at.to_date