# typed: true
require 'rails_helper'

RSpec.describe KnowledgeGraphTool, type: :model do
  let!(:user) { create(:user) }
  let!(:node1) { create(:knowledge_node, title: "Ruby", description: "Programming language", user: user) }
  let!(:node2) { create(:knowledge_node, title: "Rails", description: "Web framework", user: user) }
  let!(:node3) { create(:knowledge_node, title: "JavaScript", description: "Frontend language", user: user) }
  let!(:connection) { create(:knowledge_node_connection, knowledge_node: node1, connected_node: node2) }

  describe '#call' do
    context 'with overview analysis' do
      it 'returns graph overview statistics' do
        result = KnowledgeGraphTool.new.call(analysis_type: 'overview')

        expect(result).to include("# Knowledge Graph Overview")
        expect(result).to include("## Statistics")
        expect(result).to include("Total Nodes: 3")
        expect(result).to include("Total Connections: 1")
        expect(result).to include("## Most Connected Nodes")
        expect(result).to include("## Health Assessment")
      end
    end

    context 'with connections analysis' do
      it 'analyzes specific node connections' do
        result = KnowledgeGraphTool.new.call(
          analysis_type: 'connections',
          node_id: node1.id.to_s
        )

        expect(result).to include("# Knowledge Node Analysis: Ruby")
        expect(result).to include("## Direct Connections")
        expect(result).to include("Rails")
        expect(result).to include("## Connection Analysis")
      end

      it 'returns error when node_id is missing' do
        result = KnowledgeGraphTool.new.call(analysis_type: 'connections')

        expect(result).to eq("Error: node_id required for connections analysis")
      end

      it 'returns error when node not found' do
        result = KnowledgeGraphTool.new.call(
          analysis_type: 'connections',
          node_id: '999'
        )

        expect(result).to eq("Error: Knowledge node not found")
      end
    end

    context 'with gaps analysis' do
      let!(:user_skill) { create(:user_skill, user: user, knowledge_node: node1, level: 3) }

      it 'analyzes user knowledge gaps' do
        result = KnowledgeGraphTool.new.call(
          analysis_type: 'gaps',
          user_id: user.id.to_s
        )

        expect(result).to include("# Knowledge Gaps Analysis")
        expect(result).to include("Knowledge Gaps: 2")
        expect(result).to include("Rails")
        expect(result).to include("JavaScript")
      end

      it 'finds isolated nodes when no user specified' do
        result = KnowledgeGraphTool.new.call(analysis_type: 'gaps')

        expect(result).to include("# Isolated Knowledge Nodes")
        expect(result).to include("JavaScript") # Isolated node
      end
    end

    context 'with suggestions analysis' do
      it 'suggests new connections based on similarity' do
        # Update descriptions to create similarity
        node1.update!(description: "Ruby programming language for web development")
        node2.update!(description: "Rails web framework for Ruby")

        result = KnowledgeGraphTool.new.call(analysis_type: 'suggestions')

        expect(result).to include("# Suggested Knowledge Connections")
      end
    end

    context 'with invalid analysis_type' do
      it 'returns error message' do
        result = KnowledgeGraphTool.new.call(analysis_type: 'invalid')

        expect(result).to include("Error: Invalid analysis_type")
      end
    end
  end
end
