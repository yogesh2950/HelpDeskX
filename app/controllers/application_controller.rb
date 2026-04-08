class ApplicationController < ActionController::API
  before_action :authorize_request
  include Pundit::Authorization
  
  # Handle unauthorized errors with a JSON response
  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized
  
  private 

  def authorize_request
    header = request.headers['Authorization']
    unless header.present?
      render json: { message: "Invalid header" }, status: :unprocessable_entity
      return
    end

    token = header.split(' ').last if header
    # pp token
    decoded = JsonWebToken.decode(token)
    
    if decoded == :expired
      render json: { message: "Token expired. Please login again." }, status: :unauthorized
    elsif decoded.nil?
      render json: { message: "Invalid token" }, status: :unauthorized
    else
      @current_user = User.find_by(id: decoded[:user_id])
   end
  end

  def current_user
    @current_user 
  end

  def user_not_authorized
    render json: { error: "You are not authorized to perform this action." }, status: :forbidden
  end
end
