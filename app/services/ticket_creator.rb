class TicketCreator
    def initialize(ticket_params)
        
        @ticket_params =ticket_params
    end
    def call(current_user)
        pp current_user
         @ticket = current_user.tickets.new(@ticket_params)
        @ticket.created_by = current_user.id
        if @ticket.save
            { success: true, ticket: @ticket}
        else
            { success: false, error: @ticket.errors.full_messages}
        end
    end

    def deleteticket(ticket_id,  current_user)
        return { success: false, message: "ADmin access only..."} unless @current_user.admin?
         @ticket = Ticket.find(ticket_id)
        if @ticket.destroy
            { success: true, message: "Ticket deleted  successfully...."}
        else
            { success: false, error:@ticket.errors.full_messages}
       end
     end

end