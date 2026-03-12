class TicketsController < ApplicationController
  before_action :set_ticket, only: [:show, :destroy]
     
    def show
        render @ticket, status: :ok
    end

  def create
      @ticket = @current_user.tickets.new(ticket_params)
      @ticket.created_by = @current_user.id

      unless ticket_params[:is_approval_required].present? == true || ticket_params[:is_approval_required].present? == false
        render json: {message: "is_approval_required is only accepting true or false"}, status: :unprocessable_entity
        return
      end

      if @ticket.save
        render @ticket, status: :created
          # render json: {message: "ticket created", ticket: @ticket.as_json(except:[:priority, :is_assigned, :is_approval_required, :assigned_to])}, status: :created
      else
          render json:{error: @ticket.errors.full_messages}, status: :unprocessable_entity
      end
  end


  # def create
  #   @ticket = TicketCreator.new(ticket_params).call(@current_user)

  #   if  @ticket[:success]
  #     pp @ticket
  #    render  @ticket[:ticket], status: :created
  #   else
  #    render json: {errors: "here cant we create "}, status: :unprocessable_entity
  #   end
  # end


  # def destroy
  #   @ticket = TicketCreator.new(ticket_params).deleteticket(@current_user)

  #   if @ticket[:success]
  #     render {message: "ticket deleted successfully"}, status: : ok
  #   else
  #     render json: { errors: "somthing went wrong "}
  #   end
  # end

  def  destroy
      if @current_user.admin?
          if @ticket.destroy
              render json: {message: "Ticket deleted successfully"}
          else
              render json: {message:"Ticket not found"}, status: :not_found
          end
      else
          render json: {error: "Admin access only !"}, status: :forbidden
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
    if @current_user.admin?
      @ticket = Ticket.find_by(id: params[:id])
      permitted_params = params.permit(:status)
    elsif @current_user.agent?
      @ticket = @current_user.tickets.find_by(id: params[:id])
      permitted_params = params.permit(:status)
    else
      # @ticket = @current_user.tickets.find_by(id: params[:id])
        @ticket = Ticket.find_by(id: params[:id], created_by: @current_user.id)
      permitted_params = params.permit(:title, :description, :priority)
    end

    unless @ticket.present?
      render json: { status: false, message: "Ticket Not Found" }, status: :unprocessable_entity
      return
    end
    # Once rejected cannot update
    unless @ticket[:status] != "rejected"
      render json: { message: "Ticket is already rejected! so can't update" }, status: :unprocessable_entity
      return
    end

    unless @ticket[:status] != "closed"
      render json: { message: "Ticket is closed! so can't update" }, status: :unprocessable_entity
      return
    end
      
    if @current_user.user? && @ticket.is_assigned == true
      render json: { message: "Ticket is Assigned to Agent, You cannot update it!" }, status: :unprocessable_entity
      return
    end

    # If rejected need to specify reason for rejection
    if permitted_params[:status] == "rejected"
      reject_message = params.permit(:rejection_message)
      unless reject_message[:rejection_message].present?
        render json: {message: "Reason for rejection is needed!"}, status: :unprocessable_entity
        return
      end
      combined_params = permitted_params.merge(reject_message)
      if @ticket.update(combined_params)
        render @ticket, status: :ok
      else
        render json: { message: @ticket.erros.full_messages }, status: :unprocessable_entity
      end 
    else
      if @ticket.update( permitted_params )
        render @ticket, status: :ok
      else
        render json: { message: @ticket.errors.full_messages }, status: :unprocessable_entity
      end
    end
  end

  def assign_agent
    # Admins can assign ticket to agents
    # @current_user
    unless @current_user.admin?
      render json: { message: "You are not authorized!" }, status: :unprocessable_entity
      return
    end
        
    @ticket = Ticket.find_by(id: assign_agent_params[:ticket_id])
    # pp @ticket
    unless @ticket.present?
      render json: { message: "Ticket not found!" }, status: :unprocessable_entity
      return
    end

    @agent = User.find_by(id: assign_agent_params[:agent_id])
    unless @agent.present?
      render json: { message: "Agent not found!"}, status: :not_found
      return
    end
    unless @agent.agent?
      render json: { message: "Only agents require!!" }, status: :unprocessable_entity
      return
    end

    if @ticket.update(assigned_to: @agent.id, is_assigned: true)
       render json: {message: "Ticket is assigned", ticket: @ticket}, status: :ok
      # render @ticket, status: :ok
    else
      render json: {message: @ticket.errors.full_messages}, status: :unprocessable_entity
    end
  end

  def approve_ticket
    # Ticket is approved by admin only
    unless @current_user.admin?
      render json: { message: "You are not authorized!" }, status: :unprocessable_entity
      return
    end
    @ticket = Ticket.find_by(id: params[:id])
    # pp @ticket
    unless @ticket.present?
      render json: { status: false, message: "Ticket Not Found" }, status: :unprocessable_entity
      return
    end
    unless @ticket[:status] != "rejected"
      render json: { message: "Ticket is rejected! Ticket is already rejected! so can't update" }, status: :unprocessable_entity
      return
    end
    permitted_params = params.permit(:status)

    # if approved or rejected
    if permitted_params[:status] == "approved"
      if @ticket.update( permitted_params )
        render @ticket, status: :ok
      else
        render json: { message: @ticket.errors.full_messages }, status: :unprocessable_entity
      end
      # if rejected needs rejection message
    elsif permitted_params[:status] == "rejected"
      reject_reason = params.permit(:rejection_message)
      unless reject_reason[:rejection_message].present?
        render json: {message: "Reason for rejection is needed!"}, status: :unprocessable_entity
        return
      end

      combined_params = permitted_params.merge(reject_reason)
      if @ticket.update( combined_params )
        render @ticket, status: :ok
      else
        render json: { message: @ticket.errors.full_messages }, status: :unprocessable_entity
      end
    else
      render json: {message: "Invalid Status"}, status: :unprocessable_entity
    end
  end

  private

  def set_ticket
    @ticket = Ticket.find_by(id: params[:id])
    return if @ticket
      render json: { error: "Ticket not found" }, status: :not_found
  end

  def ticket_params
    params.permit(:title, :description, :priority, :is_approval_required)
  end

  def assign_agent_params
    params.permit(:ticket_id, :agent_id)
  end

  def show_params
    params.permit(:status, :sort, :priority)
  end
end
