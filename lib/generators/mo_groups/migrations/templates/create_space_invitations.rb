class CreateSpaceInvitations < ActiveRecord::Migration[<%= ActiveRecord::Migration.current_version %>]
  def change
    create_table :space_invitations do |t|
      t.references :inviter, null: false, foreign_key: { to_table: :users }
      t.references :space, null: false, foreign_key: { to_table: :spaces }
      t.string :email, null: false
      t.string :role, null: false, default: 'regular'
      t.string :token, null: false
      t.datetime :expires_at
      t.integer :status, null: false, default: 0

      t.timestamps
    end

    add_index :space_invitations, :token, unique: true
    add_index :space_invitations, :email
  end
end
