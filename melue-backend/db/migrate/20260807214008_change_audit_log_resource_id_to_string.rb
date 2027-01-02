class ChangeAuditLogResourceIdToString < ActiveRecord::Migration[8.1]
  def up
    remove_index :audit_logs, :resource_id
    change_column :audit_logs, :resource_id, :string
    add_index :audit_logs, :resource_id
  end

  def down
    remove_index :audit_logs, :resource_id
    change_column :audit_logs, :resource_id, :bigint, using: "CASE WHEN resource_id ~ '^[0-9]+$' THEN resource_id::bigint ELSE NULL END"
    add_index :audit_logs, :resource_id
  end
end
