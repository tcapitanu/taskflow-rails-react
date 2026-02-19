class CreateActivities < ActiveRecord::Migration[7.1]
  def change
    create_table :activities do |t|
      t.string :event, null: false
      t.string :trackable_type, null: false
      t.bigint :trackable_id, null: false
      t.references :user, null: false, foreign_key: true
      t.jsonb :metadata, default: {}

      t.timestamps
    end

    add_index :activities, [:trackable_type, :trackable_id]
  end
end
