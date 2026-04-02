if @tickets.present?
  json.total_count @tickets.count
  json.tickets do
    json.array! @tickets, partial: "sla_policies/sla_policy", as: :ticket
  end
else
  json.status true
  json.total_count 0
  json.tickets []
end
data = @tickets.group(:assigned_to).map do |agent_id, group|
      total = group.count
      within = group.count{|t| t.within_time == 1}
      {
        agent_id: agent_id, 
        total: total, 
        within_time: within_time, 
        breach_time: breach_time - within_time 
        percentage: total > 0 ? ((within.to_f/total)*100).round(2) : 0
      }
    end