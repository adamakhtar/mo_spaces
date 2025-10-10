class CreateSpaceInvitations < ActiveRecord::Migration[8.0]
  def change
    create_table :space_invitations do |t|
      t.references :inviter, null: false, foreign_key: { to_table: :space_users }
      t.references :space, null: false, foreign_key: { to_table: :spaces }
      t.string :email, null: false
      t.integer :role, null: false
      t.string :token, null: false
      t.datetime :expires_at, null: false

      t.timestamps
    end

    add_index :space_invitations, :token, unique: true
    add_index :space_invitations, [ :email, :space_id ], unique: true
  end
end
