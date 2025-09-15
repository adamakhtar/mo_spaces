class CreateSpaceUsers < ActiveRecord::Migration[<%= ActiveRecord::Migration.current_version %>]
  def change
    create_table :space_users do |t|
      t.references :user, null: true, foreign_key: { to_table: :users }
      t.references :space, null: false, foreign_key: { to_table: :spaces }
      t.integer :role, null: false
      t.integer :status, null: false, default: 0
      t.datetime :status_changed_at

      t.timestamps
    end

    add_index :space_users, [:user_id, :space_id], unique: true, name: 'index_space_users_on_user_and_space'
  end
end
