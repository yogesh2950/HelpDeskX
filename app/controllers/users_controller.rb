class UsersController < ApplicationController
    before_action :set_user, only: [:show, :destroy, :update, :assign_role]
    before_action :check_valid_user, only: [:update, :show, :destroy]
    skip_before_action :authorize_request, only: [:create, :login] 

    def index
        if @current_user.admin?
            @users=User.all
            # render json: {user_count: @users.count, user: @users}
        else
           render json: @current_user
          end

          if params[:city].present?
            @users = User.where(city: params[:city])
          end
          if params[:name].present?
            @users = User.where(name: params[:name])
          end
          if params[:role].present?
            @users = User.where(role: params[:role])
          end
          if params[:email].present?
            @users = User.where(email: params[:email])
          end
          if params[:mobile_no].present?
            @users = User.where(mobile_no: params[:mobile_no])
          end
    end
   
    def create
        @user = User.new(user_params)

        if @user.save
            render @user, status: :created
        else
            render json: { message: @user.errors.full_messages }, status: :unprocessable_entity
        end
    end

    def show
        render @user, status: :ok 
    end


    def update
      if @user.update(updated_user_params)
       render json: @user, status: :ok
      else
        render json: {errors: @user.errors.full_messages}, status: :unprocessable_entity
       end 
    end

    def assign_role
        if @current_user.admin?
        
            if @user.update(set_agent_params)
                render json: {message: "Role assigned sucessfully", user: @user}
            else
                render json: {error:"user not found"}, status: :not_found
            end
        else
            render json: {error: "Admin access only !"}, status: :unauthorized
        end
    end

    def destroy
        if @user.is_admin?
            render json: { message: "Cannot deactivate admin account" }, status: :unprocessable_entity
            return
        end
        if @user.update(is_active: false)
            render json: { message: "User deactivated successfully." }, status: :ok
        else
            render json: { message: "User is already inactive." }, status: :unprocessable_entity
        end
    end

    def activate_user
        unless @current_user.is_admin?
            render json: { message: "You are not authorized." }, status: :forbidden
            return
        end
        @user = User.find_by(id: active_user_params[:id])
        unless @user.present?
            render json: { message: "User not found" }, status: :unprocessable_entity
            return
        end
        unless @user.is_active == false
            render json: { message: "Your account is already active!"}, status: :forbidden
            return
        end
        if @user.update(is_active: true)
            render json: { message: "User activated successfully.", user: @user }, status: :ok
        else
            render json: @user.errros.full_messages, status: :unprocessable_entity
        end
    end

    def login
    # user = User.find_by(email: user_params[:email].downcase)
     @user = User.find_by(email: user_params[:email].downcase)
     if @user.present?
      if @user&.authenticate(params[:password])
       token = JsonWebToken.encode(user_id: @user.id)
      render json: { message: "Login successful", token: token }, status: :created
     else
      render json: { message: "Invalid email or password"}, status: :unauthorized
     end
    else
        render json: {error: "user not found"}, status: :not_found
   end
  end
    private

    def user_params
        params.permit(:first_name, :last_name, :email, :password, :password_confirmation, :mobile_no, :city)
    end
    
    def updated_user_params
      params.permit(:first_name, :last_name, :email, :password, :password_confirmation, :mobile_no, :city)
    end

    def set_agent_params
        params.permit(:role)
    end
    
    def set_user
        @user = User.find_by(id: params[:id])
        unless @user.present?
            render json: { message: "User not found" }, status: :unprocessable_entity
            return
        end
        unless @user.is_active
            render json: { message: "Your account has been deactivated. Please contact admin."}, status: :forbidden
            return
        end
    end

    def check_valid_user
        unless @current_user.id == @user.id
            render json: { message: "You are not authorized user." }, status: :forbidden
            return
        end
    end

    def active_user_params
        params.permit(:id)
    end
end
