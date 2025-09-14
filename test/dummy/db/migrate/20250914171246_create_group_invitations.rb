class CreateGroupInvitations < ActiveRecord::Migration[8.0]
  def change
    create_table :group_invitations do |t|
      t.references :inviter, null: false, foreign_key: { to_table: :users }
      t.references :group, null: false, foreign_key: { to_table: :groups }
      t.string :email, null: false
      t.string :token, null: false
      t.integer :status, null: false, default: 0
      t.datetime :expires_at

      t.timestamps
    end

    add_index :group_invitations, :token, unique: true
    add_index :group_invitations, :email
  end
end
