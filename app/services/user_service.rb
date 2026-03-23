class UserService

  def initialize()
  end

  def call(user_params)
    # pp user_params
    @user = User.new( user_params )
    # pp @user
    if @user.save
      { success: true, user: @user }
    else
      { success: false, user: @user }
    end
  end

  def deactivate(user)
    @user = user
    if is_admin(user)
      return { success: false, message: "Cannot deactivate admin account" }
    end
    if @user.update(is_active: false)
      { success: true, user: @user}
    else
      { success: false, user: @user}
    end
  end

  def activate(current_user, active_params)
    # Only admin can activate account
    unless is_admin(current_user)
      return {success: false, message: "You are not authorized."}
    end
    @user = User.find_by(id: active_params[:id])
    unless @user.present?
      return {success: false, message: "User not found"}
    end
    unless @user.is_active == false
      return {success: false, message: "Your account is already active!"}
    end
    if @user.update(is_active: true)
      return {success: true, user: @user}
    else
      {success: false, user: @user}
    end
  end

  def is_admin(user)
    if user.role == "admin"
      return true
    else 
      return false
    end
  end

  def is_agent(user)
    if user.role == "agent"
      return true
    else
      return false
    end
  end

  def is_user(user)
    if user.role == "user"
      return true
    else 
      return false
    end
  end
end