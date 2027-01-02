class CreateGuardians < ActiveRecord::Migration[8.1]
  def up
    return if table_exists?(:guardians)

    create_table :guardians, id: :uuid do |t|
      t.references :user, foreign_key: true
      t.string :full_name, null: false
      t.string :phone
      t.timestamps
    end
  end

  def down
    drop_table :guardians, if_exists: true
  end
end
