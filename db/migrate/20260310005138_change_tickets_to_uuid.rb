class ChangeTicketsToUuid < ActiveRecord::Migration[8.1]
  def change
    # enable_extension 'pgcrypto' unless extension_enabled?('pgcrypto')

     remove_column :tickets, :user_id
    remove_column :tickets, :assigned_to
    remove_column :tickets, :created_by
    remove_column :tickets, :id

    add_column :tickets, :id, :uuid, default: 'gen_random_uuid()', primary_key: true
    add_column :tickets, :user_id, :uuid
    add_column :tickets, :assigned_to, :uuid
    add_column :tickets, :created_by, :uuid
  end
end
