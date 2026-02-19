class CreateLabels < ActiveRecord::Migration[7.1]
  def change
    create_table :labels do |t|
      t.string :name, null: false
      t.string :color, default: "#2E86AB"
      t.references :project, null: false, foreign_key: true

      t.timestamps
    end
  end
end