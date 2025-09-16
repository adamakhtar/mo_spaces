class CreateSpaceUsers < ActiveRecord::Migration[<%= ActiveRecord::Migration.current_version %>]
  def change
    create_table :space_users do |t|
      t.references :user, null: true, foreign_key: { to_table: :users }
      t.references :space, null: false, foreign_key: { to_table: :spaces }
      t.integer :role, null: false
      t.datetime :tombstoned_at, null: true
      t.string :email, null: true

      t.timestamps
    end

    # Constraint: When role is tombstoned (100), tombstoned_at must be present
    add_check_constraint :space_users, "(role != 100) OR (role = 100 AND tombstoned_at IS NOT NULL)", name: "tombstoned_requires_timestamp"

    # Constraint: When role is tombstoned (100), email must be present
    add_check_constraint :space_users, "(role != 100) OR (role = 100 AND email IS NOT NULL)", name: "tombstoned_requires_email"

    # Constraint: Only one owner (0) per space
    add_index :space_users, [:space_id], unique: true, where: "role = 0", name: "unique_owner_per_space"

    # Constraint: Space user must be unique per space and user.
    add_index :space_users, [:user_id, :space_id], unique: true, name: 'index_space_users_on_user_and_space'

    ## Tombstoned attributes
    # Add more constraints for the attributes that copied to the space user from the user as required.

    # Constraint: Email must be unique within a space (when present).
    add_index :space_users, [:email, :space_id], unique: true, where: "email IS NOT NULL", name: "unique_email_per_space"
  end
end
