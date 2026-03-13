class TicketCreator

  def initialize(current_user)
    @current_user = current_user
  end

  def call() 
  end

  def create_ticket(ticket_params)
    if @current_user.role == "user"
      ticket = @current_user.tickets.new(ticket_params)
      ticket.created_by = @current_user.id

      unless ticket_params[:is_approval_required].present? == true || ticket_params[:is_approval_required].present? == false
        return { success: false, message: "is_approval_required must be true or false" }
      end

      if ticket.save
        { success: true, ticket: ticket }
      else
        { success: false, ticket: ticket }
      end
    else
      { success: false, message: "Only user can create tickets!" }
    end
  end
  
  def update_ticket(update_user_params, ticket_id)
    case @current_user.role
    when "admin"
      # ticket = Ticket.find_by(id: update_user_params[:id])
      ticket = Ticket.find_by(id: ticket_id)
      # pp ticket
      # permitted_params = update_user_params[:status]
      permitted_params = update_user_params.slice(:status)
      # permitted_params = update_user_params(:status)
    when "agent"
      ticket = Ticket.find_by(id: ticket_id, assigned_to: @current_user.id)
      # permitted_params = update_user_params[:status]
      permitted_params = update_user_params.slice(:status)
    when "user"
      ticket = Ticket.find_by(id: ticket_id, created_by: @current_user.id)
      # pp ticket
      # pp update_user_params[:title, :description]
      # pp "======"
      # permitted_params = update_user_params[:title, :description, :priority]
      # pp permitted_params
      permitted_params = update_user_params.slice(:title, :description, :priority)
    end

    unless ticket.present?
      return { success: false, message: "Ticket Not Found" }
    end

    # Once rejected cannot update
    unless ticket[:status] != "rejected"
      return { success: false, message: "Ticket is already rejected! so can't update" }
    end
    unless ticket[:status] != "closed"
      return { success: false, message: "Ticket is closed! so can't update" }
    end

    if update_user_params[:status].present?
      # pp TicketCreator.valid_status_change?(ticket, update_user_params[:status])
      unless TicketCreator.valid_status_change?(ticket, update_user_params[:status])
        return { success: false, message: "Invalid status transition" }
      end
    end

    if @current_user.role == "user" && ticket.is_assigned == true
      return { success: false, message: "Ticket is Assigned to Agent, You cannot update it!" }
    end

    # If rejected need to specify reason for rejection
    if permitted_params[:status] == "rejected"
      # reject_message = update_user_params[:rejection_message]
      # pp update_user_params
      unless update_user_params[:rejection_message].present?
        return { success: false, message: "Reason for rejection is needed!" }
      end
      permitted_params[:rejection_message] = update_user_params[:rejection_message]

      # combined_params = permitted_params.merge(reject_message)
      if ticket.update(permitted_params)
        return { success: true, ticket: ticket }
      else
        return { success: false, ticket: ticket}
      end 
    else
      if ticket.update(permitted_params)
        return { success: true, ticket: ticket }
      else
        return { success: false, ticket: ticket}
      end
    end

  end

  def delete_ticket(ticket_id)
    ticket = Ticket.find_by(id: ticket_id)
    unless ticket.present?
      return { success: false, message: "Ticket not found!" }
    end
    if @current_user.role == "admin"
      if ticket.destroy
        return { success: true, message: "Ticket deleted successfully" }
      else
        return { success: false, ticket: ticket }
      end
    else
      return { success: false, message: "Admin access only !" }
    end
  end


  def assign_ticket(assign_agent_params)
    unless @current_user.role == "admin"
      return { success: false, message: "You are not authorized!" }
    end
    
    ticket = Ticket.find_by(id: assign_agent_params[:ticket_id])
    unless ticket.present?
      return { success: false, message: "Ticket not found!" }
    end
    
    agent = User.find_by(id: assign_agent_params[:agent_id])
    unless agent.present?
      return { success: false, message: "Agent not found!" }
    end
    unless agent.agent?
      return { success: false, message: "Only agents are require!" }
    end
    if ticket.update(assigned_to: agent.id, is_assigned: true)
      return { success: true, ticket: ticket }
    else
      return { success: false, ticket: ticket }
    end
  end

  def approve(params, ticket_id)
    unless @current_user.role == "admin"
      return { success: false, message: "You are not authorized!"}
    end
    
    ticket = Ticket.find_by(id: ticket_id)
    unless ticket.present?
      return { success: false, message: "Ticket Not Found" }
    end
    unless ticket[:status] != "rejected"
      return { success: false, message: "Ticket is rejected! Ticket is already rejected! so can't update" }
    end
    
    # For approval
    case params[:status]
    when "approved"
      if ticket.update(status: params[:status])
        return { success: true, ticket: ticket }
      else
        return { success: false, ticket: ticket}
      end
    when "rejected"
      unless params[:rejection_message].present?
        return { success: false, message: "Reason for rejection is needed!" }
      end
      if ticket.update(status: params[:status], rejection_message: params[:rejection_message])
        return { success: true, ticket: ticket }
      else
        return { success: false, ticket: ticket }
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