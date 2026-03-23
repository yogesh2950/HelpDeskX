class AddAuthorIdToAuditLogs < ActiveRecord::Migration[8.1]
  def change
    add_column :audit_logs, :user_id, :uuid
  end
end
