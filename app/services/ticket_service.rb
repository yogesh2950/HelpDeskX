class TicketService

  def initialize(current_user, action)
    @current_user = current_user
    @action = action
  end

  def call() 
  end

  def create_ticket(ticket_params)
    # Ticket creates if logged_in is "user"
    if @current_user.role == "user"
      @ticket = @current_user.tickets.new(ticket_params)
      @ticket.created_by = @current_user.id

      unless ticket_params[:is_approval_required].present? == true || ticket_params[:is_approval_required].present? == false
        return { success: false, message: "is_approval_required must be true or false" }
      end

      @ticket.action = @action
      @ticket.current_user = @current_user.id

      if @ticket.save
        { success: true, ticket: @ticket }
      else
        { success: false, ticket: @ticket }
      end
    else
      { success: false, message: "Only user can create tickets!" }
    end
  end
  
  def update_ticket(update_user_params, ticket_id)
    case @current_user.role
    # Slicing the update_user_params based on roles
    when "admin"
      # Can update status of all tickets
      @ticket = Ticket.find_by(id: ticket_id)
      permitted_params = update_user_params.slice(:status)
    when "agent"
      # Can update status of assigned tickets
      @ticket = Ticket.find_by(id: ticket_id, assigned_to: @current_user.id)
      permitted_params = update_user_params.slice(:status)
    when "user"
      # Can update ticket params NOT status
      @ticket = Ticket.find_by(id: ticket_id, created_by: @current_user.id)
      permitted_params = update_user_params.slice(:title, :description, :priority)
    end

    unless @ticket.present?
      return { success: false, message: "Ticket Not Found" }
    end

    @ticket.action = @action
    @ticket.current_user = @current_user.id

    # Once rejected cannot update
    unless @ticket[:status] != "rejected"
      return { success: false, message: "Ticket is already rejected! so can't update" }
    end
    unless @ticket[:status] != "closed"
      return { success: false, message: "Ticket is closed! so can't update" }
    end

    if update_user_params[:status].present?
      unless TicketService.valid_status_change?(@ticket, update_user_params[:status])
        return { success: false, message: "Invalid status transition" }
      end
    end

    if @current_user.role == "user" && @ticket.is_assigned == true
      return { success: false, message: "Ticket is Assigned to Agent, You cannot update it!" }
    end

    # If rejected need to specify reason for rejection
    if permitted_params[:status] == "rejected"
      # reject_message = update_user_params[:rejection_message]
      unless update_user_params[:rejection_message].present?
        return { success: false, message: "Reason for rejection is needed!" }
      end
      permitted_params[:rejection_message] = update_user_params[:rejection_message]

      if @ticket.update(permitted_params)
        return { success: true, ticket: @ticket }
      else
        return { success: false, ticket: @ticket}
      end
    else
      if @ticket.update(permitted_params)
        return { success: true, ticket: @ticket }
      else
        return { success: false, ticket: @ticket}
      end
    end
  end

  def delete_ticket(ticket_id)
    @ticket = Ticket.find_by(id: ticket_id)
    unless @ticket.present?
      return { success: false, message: "Ticket not found!" }
    end
    @auditted = AuditLog.where(ticket_id: @ticket.id)
    @auditted.each do |audit|
      audit.destroy
    end
    pp @auditted
    @ticket.action = @action
    @ticket.current_user = @current_user.id
    if @current_user.role == "admin"
      if @ticket.destroy
        return { success: true, message: "Ticket deleted successfully" }
      else
        return { success: false, ticket: @ticket }
      end
    else
      return { success: false, message: "Admin access only !" }
    end
  end


  def assign_ticket(assign_agent_params)
    unless @current_user.role == "admin"
      return { success: false, message: "You are not authorized!" }
    end
    
    @ticket = Ticket.find_by(id: assign_agent_params[:ticket_id])
    unless @ticket.present?
      return { success: false, message: "Ticket not found!" }
    end
    
    @agent = User.find_by(id: assign_agent_params[:agent_id])
    unless @agent.present?
      return { success: false, message: "Agent not found!" }
    end
    unless @agent.agent?
      return { success: false, message: "Only agents are require!" }
    end
    
    @ticket.action = @action
    @ticket.current_user = @current_user.id

    if @ticket.update(assigned_to: @agent.id, is_assigned: true)
      return { success: true, ticket: @ticket }
    else
      return { success: false, ticket: @ticket }
    end
  end

  def approve(params, ticket_id)
    unless @current_user.role == "admin"
      return { success: false, message: "You are not authorized!"}
    end
    
    @ticket = Ticket.find_by(id: ticket_id)
    unless @ticket.present?
      return { success: false, message: "Ticket Not Found" }
    end

    @ticket.action = @action
    @ticket.current_user = @current_user.id

    unless @ticket[:status] != "rejected"
      return { success: false, message: "Ticket is rejected! Ticket is already rejected! so can't update" }
    end
    
    # For approval
    case params[:status]
    when "approved"
      if @ticket.update(status: params[:status])
        return { success: true, ticket: @ticket }
      else
        return { success: false, ticket: @ticket}
      end
    when "rejected"
      unless params[:rejection_message].present?
        return { success: false, message: "Reason for rejection is needed!" }
      end
      if @ticket.update(status: params[:status], rejection_message: params[:rejection_message])
        return { success: true, ticket: @ticket }
      else
        return { success: false, ticket: @ticket }
      end
    else
      return { success: false, message: "Invalid Status" }
    end
  end
  
  def self.valid_status_change?(ticket, new_status)
    case ticket.status
    when "open"
      ["awaiting_approval", "in_progress", "rejected"].include?(new_status)
    when "awaiting_approval"
      ["approved", "rejected"].include?(new_status)
    when "approved"
      ["in_progress"].include?(new_status)
    when "in_progress"
      ["resolved", "rejected"].include?(new_status)
    when "resolved"
      ["closed", "rejected"].include?(new_status)
    else
      false
    end
  end

def upload_states
    file = params[:file]

    return render json: { error: "File missing" }, status: :bad_request unless file

    file_path = save_file(file, "states")

    StateImportJob.perform_later(file_path)

    render json: { message: "State import started" }
  end

  def upload_cities
    file = params[:file]

    return render json: { error: "File missing" }, status: :bad_request unless file

    file_path = save_file(file, "cities")

    CityImportJob.perform_later(file_path)

    render json: { message: "City import started" }
  end

  private

  def save_file(file, type)
    timestamp = Time.current.strftime("%Y%m%d%H%M%S")
    dir = Rails.root.join("imports", "#{type}_upload_#{timestamp}")

    FileUtils.mkdir_p(dir)

    path = dir.join(file.original_filename)

    File.open(path, "wb") do |f|
      f.write(file.read)
    end

    path.to_s
  end
  queue_as :default

  def perform(file_path)
    data = parse_file(file_path)

    states = data.map do |row|
      {
        name: row["name"],
        state_code: row["state_code"],
        created_at: Time.current,
        updated_at: Time.current
      }
    end

    State.upsert_all(states, unique_by: :state_code)
  end

  private

  def parse_file(file_path)
    xlsx = Roo::Spreadsheet.open(file_path)
    sheet = xlsx.sheet(0)

    headers = sheet.row(1).map(&:downcase)

    (2..sheet.last_row).map do |i|
      Hash[[headers, sheet.row(i)].transpose]
    end
  end
  
end