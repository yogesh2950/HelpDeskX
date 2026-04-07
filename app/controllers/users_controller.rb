class UsersController < ApplicationController
  before_action :set_user, only: [:show, :deactivate_user, :update]
  before_action :check_valid_user, only: [:update, :show, :deactivate_user]
  skip_before_action :authorize_request, only: [:login, :verify_otp] 

  def index
    if current_user.role == "admin"
      users = User.all.where(is_active: true)
    else
      users = User.where(id: current_user.id)
      # render @users, status: :ok
    end
    #  Search_filter
    # @users = User.where(city: search_params[:city])
    # @users = User.where("Lower(city) = ?", search_params[:city].downcase)
    users = users.where('city ILIKE ?', "%#{search_params[:city]}%") if search_params[:city].present?
    # @users = User.where(city: search_params[:city]) if search_params[:city].present?
    
    users  = users.where('mobile_no ILIKE ? OR city ILIKE ?', search_params[:mobile_no, :city]) if search_params[:mobile_no].present && search_params[:city].present?
    users = users.where(role: search_params[:role]) if search_params[:role].present?
    @users = users
  end
  
  def create
    unless current_user.role == "admin"
      render json: {message: "You're not authorized"}, status: :unprocessable_entity
      return
    end
    result = UserService.new().call(user_params)
    # @user = result[:user]
    # if result[:success]
    #   render @user, status: :created
    # else
    #   render json: {message: @user.errors.full_messages}, status: :unprocessable_entity
    # end
    if result[:success]
      @user = result[:user]
      render @user, status: :created
    else
      if result[:message].present?
        render json: {message: result[:message]}, status: :unprocessable_entity
      else
        render json: {message: result[:user].errors.full_messages}, status: :unprocessable_entity
      end
    end
  end

  def show
    render @user, status: :ok 
  end

  def update
    if @user.update(user_params)
      render @user, status: :ok
    else
      render json: {errors: @user.errors.full_messages}, status: :unprocessable_entity
    end 
  end

  def assign_role
    if current_user.admin?
      @user = User.find_by(id: params[:id])
      
      if @user.update(set_agent_params)
        render @user, status: :ok
      else
        render json: {message: @user.errors.full_messages}, status: :unprocessable_entity
      end
    else
      render json: {error: "Admin access only !"}, status: :unauthorized
    end
  end

  def deactivate_user
    result = UserService.new().deactivate(@user)
    if result[:success]
      render json: {message: "User deactivated successfully."}, status: :ok
    else
      render json: {message: result[:message]}, status: :unprocessable_entity
    end
  end

  def activate_user 
    result = UserService.new().activate(current_user, active_user_params)
    if result[:success]
      render json: {message: "User Activated successfully."}, status: :ok
    else
      render json: {message: result[:message]}, status: :unprocessable_entity
    end
  end

  def login
    @user = User.find_by(email: user_params[:email].downcase)
    # pp @user
    if @user.present?
      if @user&.authenticate(params[:password])

        # Calling Otp model method
        # @otp_record = Otp.generate_otp(@user.id)

        # If same user has sent same otp after retrying
        one_time_pass = rand(1000..9999)
        # pp one_time_pass
        begin
          @otp_record = @user.otps.new(otp: one_time_pass, user_id: @user.id, timestamp: Time.current)
          @otp_record.save
        rescue ActiveRecord::RecordNotUnique
          # pp "Retrying OTP"
          one_time_pass = rand(1000..9999)
          @otp_record = Otp.find_by(user_id: @user.id)
          @otp_record.update(otp: one_time_pass) if @otp_record
          @otp_record.save
        end
        # pp "SAVED"

        # Calling otp job
        SendOtpJob.perform_later(@user, @otp_record.otp)
        # pp "sendingemail"
        render json: { message: "Sending email..." }, status: :ok
        return
      else
        render json: { message: "Invalid email or password"}, status: :unprocessable_entity
        return
      end
    else
      render json: {error: "user not found"}, status: :not_found
      return
    end
  end
  
  def verify_otp
    # pp "INSIDE VERIFY OTP"
    @user = User.find_by(email: verify_params[:email].downcase)
    # pp @user
    unless @user.present?
      render json: { message: "User not found!" }, status: :unprocessable_entity
      return
    end

    @otp = Otp.find_by(user_id: @user.id)
    # pp @otp.otp
    if @otp&.valid_otp(verify_params[:otp])
      # pp verify_params[:otp]
      token = JsonWebToken.encode(user_id: @user.id)
      # pp token
      render json: { message: "Login successful", token: token }, status: :ok
    else
      # pp "n kbik"
      render json: { message: "Login failed! Please try again" }, status: :unauthorized
    end
  
  end
  
  private

  def verify_params
    params.permit(:email, :otp)
  end

  def user_params
    params.permit(:first_name, :last_name, :email, :password, :password_confirmation, :mobile_no, :city, :additional_email, :state)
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
    unless current_user.id == @user.id
      render json: { message: "You are not authorized user." }, status: :forbidden
      return
    end
  end

  def active_user_params
    params.permit(:id)
  end

  def search_params
    params.permit(:city, :mobile_no, :role)
  end
end
