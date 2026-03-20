class CreateAuditLogs < ActiveRecord::Migration[8.1]
  def change
    create_table :audit_logs, id: :uuid do |t|
      t.references :ticket, null: false, foreign_key: true, type: :uuid
      t.string :action
      t.string :audited_type
      t.uuid :audited_id
      t.text :changes_made

      t.timestamps
    end
  end
end
