# json.extract! ticket, :id, :title, :description, :status
# json.url ticket_url(ticket, format: :json) 

json.ticket_id ticket.id 
json.ticket_title ticket.title 
json.ticket_description ticket.description 
json.ticket_status ticket.status
json.is_approval_needed ticket.is_approval_required
json.priority ticket.priority
json.assigned_to ticket.assigned_to if ticket.assigned_to.present?
json.rejection_message ticket.rejection_message if ticket.rejection_message.present?
json.created_at ticket.created_at.to_date
json.first_response_at ticket.first_response_at
json.sla_expired_at ticket.sla_expired_at
json.resolved_at ticket.resolved_at
json.sla_policies_id ticket.sla_policies_id
