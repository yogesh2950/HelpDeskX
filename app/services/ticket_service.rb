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
      # pp "hhhhhhhhhhhh", @ticket
      @ticket.created_by = @current_user.id

      # Extra validation for taking boolean true/false instead truthy/falsy values
      unless ticket_params[:is_approval_required].present? == true || ticket_params[:is_approval_required].present? == false
        return { success: false, message: "is_approval_required must be true or false" }
      end

      @ticket.action = @action
      @ticket.current_user = @current_user.id
      # pp @ticket.priority
      # policy = SlaPolicy.find_by(priority: @ticket.priority)
      policy = SlaPolicy.find_by(priority: Ticket.priorities[@ticket.priority])
      # pp policy
      unless policy.present?
        return { success: false, message: "Priority is invalid! Please enter again" }
      end

      @ticket.sla_policy = policy
      # @ticket.sla_policies_id = policy.id

      # initial_time = Time.current.hour
      # pp initial_time.hours.from_now.class
      
      # @ticket.first_response_at = (initial_time + policy.response_time.hours)
      # pp @ticket.first_response_at
   
      # @ticket.sla_expires_at = (initial_time + policy.resolution_time.hours)
      # pp @ticket.sla_expires_at
      # pp "here"
      # pp @ticket
      if @ticket.save 
        initial_time = @ticket.created_at

        @ticket.first_response_at = (initial_time + policy.response_time.hours)
        @ticket.sla_expires_at = (initial_time + policy.resolution_time.hours)

        @ticket.save
        { success: true, ticket: @ticket }
      else
        # pp "there"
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
    # pp @auditted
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
    # pp "ttttttttttttttttttttttttt", @ticket
    unless @ticket.present?
      return { success: false, message: "Ticket not found!" }
    end
    
    @agent = User.find_by(id: assign_agent_params[:agent_id])
    # pp "aaaaaaaaaaaaaaaaaaaaaaa", @agent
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

  
end