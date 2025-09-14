class CreateGroupUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :group_users do |t|
      t.references :user, null: true, foreign_key: { to_table: :users }
      t.references :group, null: false, foreign_key: { to_table: :groups }
      t.string :role, null: false, default: 'regular'
      t.integer :status, null: false, default: 0
      t.datetime :status_changed_at

      t.timestamps
    end

    add_index :group_users, [:user_id, :group_id], unique: true, name: 'index_group_users_on_user_and_group'
  end
end
