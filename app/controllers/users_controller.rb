class UsersController < ApplicationController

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

 def updated_user_params
    params.permit(:name, :email, :password_digest, :mobile_no, :city, :role, :is_active)
 end
    before_action :set_user, only: [:show, :destroy]
    def create
        @user = User.new(user_params)

        if @user.save
            render json: @user, status: :created
        else
            render json: { message: @user.errors.full_messages }, status: :unprocessable_entity
        end
    end

    def show
        render json: @user, status: :ok 
    end

    def destroy
        if @user.update(is_active: false)
            render json: { message: "User deactivated successfully." }, status: :ok
        else
          render json: { message: "User is already inactive." }, status: :unprocessable_entity
        end
    end

    def login
        pp "login here"
    end

    private

    def user_params
        # These parameters will require after JWT_Auth
        # params.permit(:name, :email, :password, :password_confirmation, :mobile_no, :city)
        # temporary use these
        params.permit(:name, :email, :mobile_no, :password_digest, :city)
    end

    def set_user
        @user = User.find_by(id: params[:id])
        unless @user.present?
            render json: { message: "User not found" }, status: :unprocessable_entity
            return
        end
        unless @user.is_active == true
            render json: { message: "Your account has been deactivated. Please contact admin."}, status: :forbidden
            return
        end
    end
end
