class CreateSpaces < ActiveRecord::Migration[<%= ActiveRecord::Migration.current_version %>]
  def change
    create_table :spaces do |t|
      t.timestamps
    end
  end
end
