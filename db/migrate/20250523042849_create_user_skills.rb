class CreateUserSkills < ActiveRecord::Migration[8.0]
  def change
    create_table :user_skills do |t|
      t.references :user, null: false, foreign_key: true
      t.references :knowledge_node, null: false, foreign_key: true
      t.integer :level, null: false
      t.float :spike_rating, default: 0.0

      t.timestamps
    end

    add_index :user_skills, [ :user_id, :knowledge_node_id ], unique: true

    # Note: Level range validation (1-5) will be implemented in the model
  end
end
