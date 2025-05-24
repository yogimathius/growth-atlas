class CreateKnowledgeNodes < ActiveRecord::Migration[8.0]
  def change
    create_table :knowledge_nodes do |t|
      t.string :title, null: false
      t.text :description
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end

    add_index :knowledge_nodes, :title
  end
end
