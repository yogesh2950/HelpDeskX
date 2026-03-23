class ActivityLogger

  def initialize()
  end

  def activity_log(saved_changes:, type:, action:, current_user:, ticket_id:)
    return unless saved_changes.any?

    if saved_changes.empty?
      return
    end

    AuditLog.create(
      user_id: current_user,
      action: action,
      model_type: type,
      reference_id: ticket_id,
      ticket_id: ticket_id,
      changes_made: saved_changes.to_json
    )
  end

end