class CreateJoinTableKnowledgeNodesTags < ActiveRecord::Migration[8.0]
  def change
    create_join_table :knowledge_nodes, :tags do |t|
      t.index [ :knowledge_node_id, :tag_id ], unique: true
      t.index [ :tag_id, :knowledge_node_id ]
    end
  end
end
