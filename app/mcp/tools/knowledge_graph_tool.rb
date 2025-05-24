# typed: true
# MCP Tool for analyzing knowledge graph connections and structure

class KnowledgeGraphTool < FastMcp::Tool
  description "Analyze knowledge graph connections, find gaps, and suggest improvements"

  arguments do
    optional(:node_id).filled(:string).description("Specific knowledge node ID to analyze")
    optional(:user_id).filled(:string).description("User ID to analyze knowledge gaps for")
    optional(:analysis_type).filled(:string).description("Type of analysis: 'overview', 'connections', 'gaps', 'suggestions'")
    optional(:depth).filled(:integer).description("Connection depth to analyze (default: 2)")
  end

  def call(node_id: nil, user_id: nil, analysis_type: 'overview', depth: 2)
    case analysis_type
    when 'overview'
      analyze_overall_structure
    when 'connections'
      return error_response("node_id required for connections analysis") unless node_id
      analyze_node_connections(node_id, depth)
    when 'gaps'
      if user_id
        analyze_user_gaps(user_id)
      else
        find_isolated_nodes
      end
    when 'suggestions'
      suggest_new_connections
    else
      error_response("Invalid analysis_type. Use: 'overview', 'connections', 'gaps', or 'suggestions'")
    end
  end

  private

  def error_response(message)
    "Error: #{message}"
  end

  def analyze_overall_structure
    nodes = KnowledgeNode.includes(:knowledge_node_connections)
    total_nodes = nodes.count
    total_connections = KnowledgeNodeConnection.count / 2 # Bidirectional

    most_connected = nodes.joins(:knowledge_node_connections)
                         .group('knowledge_nodes.id')
                         .order('COUNT(knowledge_node_connections.id) DESC')
                         .limit(5)
                         .pluck(:title, 'COUNT(knowledge_node_connections.id)')

    isolated_count = KnowledgeNode.left_joins(:knowledge_node_connections)
                                  .where(knowledge_node_connections: { id: nil })
                                  .count

    density = total_nodes > 1 ? total_connections.to_f / (total_nodes * (total_nodes - 1) / 2) : 0

    output = []
    output << "# Knowledge Graph Overview"
    output << ""
    output << "## Statistics"
    output << "- **Total Nodes**: #{total_nodes}"
    output << "- **Total Connections**: #{total_connections}"
    output << "- **Graph Density**: #{(density * 100).round(2)}%"
    output << "- **Isolated Nodes**: #{isolated_count}"
    output << ""
    output << "## Most Connected Nodes"
    most_connected.each do |title, count|
      output << "- **#{title}**: #{count} connections"
    end
    output << ""
    output << "## Health Assessment"

    if density < 0.1
      output << "🔴 **Low Connectivity**: The graph is sparsely connected. Consider adding more relationships."
    elsif density < 0.3
      output << "🟡 **Moderate Connectivity**: The graph has reasonable connections but could be improved."
    else
      output << "🟢 **Well Connected**: The graph has strong connectivity between nodes."
    end

    if isolated_count > 0
      output << "⚠️  **Isolated Knowledge**: #{isolated_count} nodes have no connections and need integration."
    end

    output.join("\n")
  end

  def analyze_node_connections(node_id, depth)
    node = KnowledgeNode.find_by(id: node_id)
    return error_response("Knowledge node not found") unless node

    direct_connections = node.connected_nodes.includes(:user)

    output = []
    output << "# Knowledge Node Analysis: #{node.title}"
    output << ""
    output << "**Description**: #{node.description}"
    output << "**Owner**: #{node.user.name}"
    output << ""
    output << "## Direct Connections (#{direct_connections.count})"

    if direct_connections.any?
      direct_connections.each do |connected_node|
        output << "- **#{connected_node.title}** (#{connected_node.user.name})"
        output << "  #{connected_node.description}"
      end
    else
      output << "*No direct connections found*"
    end

    if depth > 1 && direct_connections.any?
      output << ""
      output << "## Indirect Connections (via direct connections)"

      indirect_nodes = Set.new
      direct_connections.each do |connected_node|
        connected_node.connected_nodes.where.not(id: [node.id] + direct_connections.pluck(:id)).each do |indirect_node|
          indirect_nodes.add({
            title: indirect_node.title,
            description: indirect_node.description,
            via: connected_node.title
          })
        end
      end

      if indirect_nodes.any?
        indirect_nodes.first(10).each do |indirect_node|
          output << "- **#{indirect_node[:title]}** (via #{indirect_node[:via]})"
          output << "  #{indirect_node[:description]}"
        end
      else
        output << "*No indirect connections found*"
      end
    end

    # Connection strength analysis
    max_possible = KnowledgeNode.count - 1
    connection_strength = direct_connections.count.to_f / max_possible

    output << ""
    output << "## Connection Analysis"
    output << "- **Connection Strength**: #{(connection_strength * 100).round(2)}%"

    if connection_strength < 0.05
      output << "- **Status**: 🔴 Poorly connected - needs more relationships"
    elsif connection_strength < 0.2
      output << "- **Status**: 🟡 Moderately connected - could benefit from more links"
    else
      output << "- **Status**: 🟢 Well connected - good integration with knowledge graph"
    end

    output.join("\n")
  end

  def analyze_user_gaps(user_id)
    user = User.find_by(id: user_id)
    return error_response("User not found") unless user

    user_nodes = user.user_skills.includes(:knowledge_node).map(&:knowledge_node)
    all_nodes = KnowledgeNode.all
    gaps = all_nodes - user_nodes

    output = []
    output << "# Knowledge Gaps Analysis: #{user.name}"
    output << ""
    output << "## Summary"
    output << "- **Total Knowledge Nodes**: #{all_nodes.count}"
    output << "- **User's Skills**: #{user_nodes.count}"
    output << "- **Knowledge Gaps**: #{gaps.count}"
    output << ""

    if gaps.any?
      # Find gaps connected to user's existing knowledge
      connected_gaps = gaps.select do |gap_node|
        gap_node.connected_nodes.any? { |connected| user_nodes.include?(connected) }
      end

      if connected_gaps.any?
        output << "## Recommended Learning (Connected to Current Skills)"
        connected_gaps.first(5).each do |node|
          connections = node.connected_nodes & user_nodes
          output << "- **#{node.title}**"
          output << "  #{node.description}"
          output << "  *Connected to your skills: #{connections.map(&:title).join(', ')}*"
          output << ""
        end
      end

      # Show other gaps
      other_gaps = gaps - connected_gaps
      if other_gaps.any?
        output << "## Other Learning Opportunities"
        other_gaps.first(5).each do |node|
          output << "- **#{node.title}**: #{node.description}"
        end
      end
    else
      output << "🎉 **No knowledge gaps found!** You have skills in all available knowledge areas."
    end

    output.join("\n")
  end

  def find_isolated_nodes
    isolated = KnowledgeNode.left_joins(:knowledge_node_connections)
                           .where(knowledge_node_connections: { id: nil })
                           .includes(:user)

    output = []
    output << "# Isolated Knowledge Nodes"
    output << ""
    output << "Found #{isolated.count} nodes with no connections:"
    output << ""

    if isolated.any?
      isolated.limit(10).each do |node|
        output << "- **#{node.title}** (#{node.user.name})"
        output << "  #{node.description}"
        output << ""
      end

      if isolated.count > 10
        output << "*... and #{isolated.count - 10} more*"
      end

      output << ""
      output << "## Recommendations"
      output << "- Review these isolated nodes for potential connections"
      output << "- Consider if they represent unique knowledge areas or need better integration"
      output << "- Look for conceptual relationships with existing connected nodes"
    else
      output << "🟢 **No isolated nodes found!** All knowledge nodes are connected to the graph."
    end

    output.join("\n")
  end

  def suggest_new_connections
    nodes = KnowledgeNode.all
    suggestions = []

    nodes.each do |node1|
      nodes.where('id > ?', node1.id).each do |node2|
        # Skip if already connected
        next if KnowledgeNodeConnection.exists?(
          knowledge_node: node1,
          connected_node: node2
        )

        similarity = calculate_similarity(node1, node2)
        if similarity > 0.3
          suggestions << {
            source: { id: node1.id, title: node1.title },
            target: { id: node2.id, title: node2.title },
            similarity_score: similarity,
            reasoning: generate_connection_reasoning(node1, node2)
          }
        end
      end
    end

    suggestions.sort_by! { |s| -s[:similarity_score] }

    output = []
    output << "# Suggested Knowledge Connections"
    output << ""

    if suggestions.any?
      output << "Found #{suggestions.count} potential connections:"
      output << ""

      suggestions.first(10).each_with_index do |suggestion, index|
        output << "#{index + 1}. **#{suggestion[:source][:title]}** ↔ **#{suggestion[:target][:title]}**"
        output << "   - Similarity: #{(suggestion[:similarity_score] * 100).round}%"
        output << "   - Reasoning: #{suggestion[:reasoning]}"
        output << ""
      end

      if suggestions.count > 10
        output << "*... and #{suggestions.count - 10} more suggestions*"
      end
    else
      output << "No new connections suggested. The knowledge graph may already be well-connected, or nodes may need more descriptive content."
    end

    output.join("\n")
  end

  def calculate_similarity(node1, node2)
    # Simple similarity based on title and description word overlap
    words1 = (node1.title + " " + node1.description).downcase.split(/\W+/)
    words2 = (node2.title + " " + node2.description).downcase.split(/\W+/)

    common_words = words1 & words2
    total_words = (words1 + words2).uniq.length

    return 0 if total_words == 0
    common_words.length.to_f / total_words
  end

  def generate_connection_reasoning(node1, node2)
    words1 = (node1.title + " " + node1.description).downcase.split(/\W+/)
    words2 = (node2.title + " " + node2.description).downcase.split(/\W+/)
    common = words1 & words2

    if common.any?
      "Shares common concepts: #{common.first(3).join(', ')}"
    else
      "Potential conceptual relationship"
    end
  end
end
