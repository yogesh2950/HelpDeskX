class UsersController < ApplicationController
  before_action :set_user, only: [:update ]

 def index
    user = User.all
    render json: {user_count: user.count, user:user}
 end

 def update

   if user.update(updated_user_params)
      render json: {message: " User updated successfully", user: @user}, status: :ok
   else
      render json: {errors: user.errors.full_messages}, status: :unprocessable_entity
   end
     
 end


private


 def set_user
    user = User.find_by(id: params[:id])
    pp user
 end

 def updated_user_params
    params.permit(:name, :email, :password_digest, :mobile_no, :city, :role, :is_active)
 end
end
