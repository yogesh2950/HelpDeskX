# json.extract! ticket, :id, :created_at, :updated_at
# json.url ticket_url(ticket, format: :json)


json.ticket_title ticket.title
json.ticket_description ticket.description
json.approval_required ticket.is_approval_required
json.priority ticket.priority
json.status ticket.status
json.is_assigned ticket.is_assigned
json.assigned_to ticket.assigned_to