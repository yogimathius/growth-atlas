class CreateKnowledgeNodeConnections < ActiveRecord::Migration[8.0]
  def change
    create_table :knowledge_node_connections do |t|
      t.references :knowledge_node, null: false, foreign_key: true
      t.references :connected_node, null: false
      t.timestamps
    end

    add_index :knowledge_node_connections, [ :knowledge_node_id, :connected_node_id ], unique: true, name: 'idx_knowledge_connections_unique'

    # Note: Foreign key constraint will be handled through ActiveRecord associations
  end
end
