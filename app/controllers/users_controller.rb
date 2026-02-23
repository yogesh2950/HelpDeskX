class UsersController < ApplicationController
    before_action :set_user, only: [:show, :destroy, :update]
    skip_before_action :authorize_request, only: [:create, :login]

    def index
      user = User.all
      render json: {user_count: user.count, user:user}
    end
   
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


    def update
      if @user.update(updated_user_params)
       render json: {message: " User updated successfully", user: @user}, status: :ok
      else
        render json: {errors: user.errors.full_messages}, status: :unprocessable_entity
       end 
    end

    def destroy
        if @user.update(is_active: false)
            render json: { message: "User deactivated successfully." }, status: :ok
        else
            render json: { message: "User is already inactive." }, status: :unprocessable_entity
        end
    end

    def login
    # user = User.find_by(email: user_params[:email].downcase)
     user = User.find_by(email: user_params[:email].downcase)
     
    if user&.authenticate(params[:password])
   
     if user.is_active || !user.is_deleted
      token = JsonWebToken.encode(user_id: user.id)

      render json: { message: "Login successful", token: token }
     else
      render json: { message: "Invalid email or password"}, status: :unauthorized
     end
   end
  end
    private

    def user_params
    params.permit(:name, :email, :password, :password_confirmation, :mobile_no, :city)
    end
    
    def updated_user_params
      params.permit(:name, :email, :password_digest, :mobile_no, :city, :role, :is_active)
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
