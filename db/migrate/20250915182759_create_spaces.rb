class CreateSpaces < ActiveRecord::Migration[8.0]
  def change
    create_table :spaces do |t|
      t.string :name, null: false, limit: 60
      t.string :subdomain, null: false, limit: 16

      t.timestamps
    end

    add_index :spaces, :subdomain, unique: true
    add_check_constraint :spaces, "char_length(subdomain) BETWEEN 3 AND 16", name: "subdomain_length_check"
  end
end
