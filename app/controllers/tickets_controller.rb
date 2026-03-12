class TicketsController < ApplicationController
  before_action :set_ticket, only: [:show]
     
    def show
      render @ticket, status: :ok
    end

  def create
    result = TicketCreator.new(@current_user).create_ticket(ticket_params)
    if result[:success]
      @ticket = result[:ticket]
      render @ticket, status: :created
    else
      if result[:message].present?
        render json: {message: result[:message]}, status: :unprocessable_entity
      else
        render json: {message: result[:ticket].errors.full_messages}, status: :unprocessable_entity
      end
    end
  end

  def  destroy
    result = TicketCreator.new(@current_user).delete_ticket(params[:id])
    if result[:success]
      render json: {message: result[:message]}, status: :ok
    else
      if result[:message].present?
        render json: {message: result[:message]}, status: :unprocessable_entity
      else
        render json: {message: result[:ticket].errors.full_messages}, status: :unprocessable_entity
      end
    end
  end

  def index
    if @current_user.admin?
      @tickets = Ticket.all
    elsif @current_user.agent?
      @tickets = Ticket.where(assigned_to: @current_user.id)
    else
      @tickets = Ticket.where(created_by: @current_user.id)
    end
    # Sort by status
    @tickets = @tickets.by_status(show_params) if show_params[:status].present?
    @tickets = @tickets.by_order(show_params) if show_params[:sort].present?
    @tickets = @tickets.order_by_priority(show_params) if show_params[:priority].present?

    # render json: {ticket_count: @tickets.count, ticket:@tickets}, status: :ok
  end

  def update
    # Only admins and agents can update status; user only updates fields except status of the ticket
    # if @current_user.admin?
    #   @ticket = Ticket.find_by(id: params[:id])
    #   permitted_params = params.permit(:status)
    # elsif @current_user.agent?
    #   @ticket = @current_user.tickets.find_by(id: params[:id])
    #   permitted_params = params.permit(:status)
    # else
    #   # @ticket = @current_user.tickets.find_by(id: params[:id])
    #   @ticket = Ticket.find_by(id: params[:id], created_by: @current_user.id)
    #   permitted_params = params.permit(:title, :description, :priority)
    # end

    # unless @ticket.present?
    #   render json: { status: false, message: "Ticket Not Found" }, status: :unprocessable_entity
    #   return
    # end
    # Once rejected cannot update
    # unless @ticket[:status] != "rejected"
    #   render json: { message: "Ticket is already rejected! so can't update" }, status: :unprocessable_entity
    #   return
    # end

    # unless @ticket[:status] != "closed"
    #   render json: { message: "Ticket is closed! so can't update" }, status: :unprocessable_entity
    #   return
    # end

    # if permitted_params[:status].present?  
    #   unless @ticket.valid_status_change?(permitted_params[:status])
    #     render json: { message: "Invalid status transition" }
    #     return
    #   end
    # end
      
    # if @current_user.user? && @ticket.is_assigned == true
    #   render json: { message: "Ticket is Assigned to Agent, You cannot update it!" }, status: :unprocessable_entity
    #   return
    # end

    # If rejected need to specify reason for rejection
    # if permitted_params[:status] == "rejected"
    #   reject_message = params.permit(:rejection_message)
    #   unless reject_message[:rejection_message].present?
    #     render json: {message: "Reason for rejection is needed!"}, status: :unprocessable_entity
    #     return
    #   end
    #   combined_params = permitted_params.merge(reject_message)
    #   if @ticket.update(combined_params)
    #     render @ticket, status: :ok
    #   else
    #     render json: { message: @ticket.erros.full_messages }, status: :unprocessable_entity
    #   end 
    # else
    #   if @ticket.update( permitted_params )
    #     render @ticket, status: :ok
    #   else
    #     render json: { message: @ticket.errors.full_messages }, status: :unprocessable_entity
    #   end
    # end




    result = TicketCreator.new(@current_user).update_ticket(update_params, params[:id])
    if result[:success]
      @ticket = result[:ticket]
      render @ticket, status: :ok
    else
      if result[:message].present?
        render json: {message: result[:message]}, status: :unprocessable_entity
      else
        render json: {message: result[:ticket].errors.full_messages}, status: :unprocessable_entity
      end
    end
  end

  def assign_agent
    # Admin assigns to agents
    result = TicketCreator.new(@current_user).assign_ticket(assign_agent_params)
    if result[:success]
      @ticket = result[:ticket]
      render @ticket, status: :ok
    else
      render json: {message: result[:message]}, status: :unprocessable_entity
    end
  end

  def approve_ticket
    # Ticket is approved by admin only
    result = TicketCreator.new(@current_user).approve(approve_params, params[:id])
    if result[:success]
      @ticket = result[:ticket]
      render @ticket, status: :ok
    else
      render json: {message: result[:message]}, status: :unprocessable_entity
    end
  end

  private

  def set_ticket
    @ticket = @current_user.tickets.find_by(id: params[:id])
    return if @ticket
      render json: { error: "Ticket not found" }, status: :not_found
  end

  def ticket_params
    params.permit(:title, :description, :priority, :is_approval_required)
  end

  def update_params
    params.permit(:title, :description, :priority, :status, :rejection_message)
  end

  def assign_agent_params
    params.permit(:ticket_id, :agent_id)
  end

  def show_params
    params.permit(:status, :sort, :priority)
  end

  def approve_params
    params.permit(:ticket_id, :rejection_message, :status)
  end
end
