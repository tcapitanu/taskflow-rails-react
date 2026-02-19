class CreateProjects < ActiveRecord::Migration[7.1]
  def change
    create_table :projects do |t|
      t.string :name, null: false
      t.text :description
      t.string :status, default: "active"
      t.references :owner, null: false, foreign_key: { to_table: :users }

      t.timestamps
    end
  end
end