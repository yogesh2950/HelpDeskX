# json.extract! ticket, :id, :title, :description, :status
# json.url ticket_url(ticket, format: :json) 

json.ticket_id ticket.id 
json.ticket_title ticket.title 
json.ticket_description ticket.description 
json.ticket_status ticket.status
json.is_approval_needed ticket.is_approval_required
json.priority ticket.priority
json.assigned_to ticket.assigned_to
json.rejection_message ticket.rejection_message