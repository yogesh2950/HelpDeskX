class UsersController < ApplicationController
  before_action :set_user, only: [:show, :destroy, :update]
  before_action :check_valid_user, only: [:update, :show, :destroy]
  skip_before_action :authorize_request, only: [:create, :login] 

  def index
    if @current_user.admin?
    @users = User.all
    # pp "=======", @users.class
    else
    render json: {message: "You are not authorized User!" }, status: :unauthorized
  end
  #  Search_filter
      # @users = User.where(city: search_params[:city])
      # @users = User.where("Lower(city) = ?", search_params[:city].downcase)
      @users = User.where('city ILIKE ?', search_params[:city]) if search_params[:city].present?
      @users  = User.where('mobile_no ILIKE ?', search_params[:mobile_no]) if search_params[:mobile_no].present?

    # if search_params[:city].present? && search_params[:mobile_no].present?
    #   @users = User.where("city ILIKE ? AND mobile_no ILIKE ?", search_params[:city], search_params[:mobile_no])
    # end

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
      render @user, status: :ok
    else
      render json: {errors: @user.errors.full_messages}, status: :unprocessable_entity
      end 
  end

  def assign_role
    if @current_user.admin?
        @user = User.find_by(id: params[:id])
        
        if @user.update(set_agent_params)
            render @user, status: :ok
        else
            render json: {error:@user.errors.full_messages}, status: :unprocessable_entity
        end
    else
        render json: {error: "Admin access only !"}, status: :unauthorized
    end
  end

  def destroy
    # pp @user
    if @user.admin?
      render json: { message: "Cannot deactivate admin account" }, status: :forbidden
      return
    end
    unless @user.is_active == true
      render json: { message: "User is already deactivated successfully."}, status: :unprocessable_entity
      return
    end

    if @user.update(is_active: false)
      render json: { message: "User deactivated successfully." }, status: :ok
    else
      render json: { message: @user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def activate_user
    unless @current_user.admin?
      render json: { message: "You are not authorized." }, status: :forbidden
      return
    end
    @user = User.find_by(id: active_user_params[:id])
    unless @user.present?
      render json: { message: "User not found" }, status: :unprocessable_entity
      return
    end
    # pp @user
    unless @user.is_active == false
      render json: { message: "Your account is already active!"}, status: :forbidden
      return
    end
    if @user.update(is_active: true)
      render json: { message: "User activated successfully."}, status: :ok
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
    unless @user.is_active?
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

  def search_params
    params.permit(:city, :mobile_no)
  end
end
