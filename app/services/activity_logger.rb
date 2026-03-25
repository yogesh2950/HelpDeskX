class ActivityLogger

  def initialize()
  end

  def activity_log(saved_changes:, type:, action:, current_user:, ticket_id:)
    if saved_changes.empty?
      return
    end
    begin
      AuditLog.create(
        user_id: current_user,
        action: action,
        model_type: type,
        reference_id: ticket_id,
        ticket_id: ticket_id,
        changes_made: saved_changes.to_json
      )
    rescue => e
      puts "Error occured while creating AuditLogs#{e.message}"
    end
  end

end