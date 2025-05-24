# typed: true
# Growth Atlas custom tools for Roast workflows

module GrowthAtlas
  module Tools
    module UserAnalyzer
      extend self

      def self.included(base)
        base.class_eval do
          function(
            :analyze_user_skills,
            "Analyze a user's skill profile and identify patterns",
            user_id: { type: "string", description: "User ID to analyze" },
            include_recommendations: { type: "boolean", default: false, description: "Include learning recommendations" }
          ) do |params|
            UserAnalyzer.analyze_skills(params[:user_id], params[:include_recommendations])
          end

          function(
            :get_user_growth_timeline,
            "Get chronological growth events for a user",
            user_id: { type: "string", description: "User ID" },
            days_back: { type: "integer", default: 30, description: "Number of days to look back" }
          ) do |params|
            UserAnalyzer.growth_timeline(params[:user_id], params[:days_back])
          end
        end
      end

      def analyze_skills(user_id, include_recommendations = false)
        user = User.find_by(id: user_id)
        return { error: "User not found" } unless user

        skills = user.user_skills.includes(:knowledge_node)

        analysis = {
          user_name: user.name,
          total_skills: skills.count,
          skill_breakdown: skills.group_by(&:level).transform_values(&:count),
          top_skills: skills.where('level >= ?', 4).map do |skill|
            {
              knowledge_node: skill.knowledge_node.title,
              level: skill.level,
              spike_rating: skill.spike_rating
            }
          end,
          learning_areas: skills.where('level <= ?', 2).map do |skill|
            {
              knowledge_node: skill.knowledge_node.title,
              level: skill.level,
              potential: skill.spike_rating
            }
          end
        }

        if include_recommendations
          recommendations = RecommendationService.generate_for_user(user)
          analysis[:recommendations] = recommendations.map do |rec|
            {
              type: rec.type,
              title: rec.title,
              confidence: rec.confidence_score
            }
          end
        end

        analysis
      end

      def growth_timeline(user_id, days_back = 30)
        user = User.find_by(id: user_id)
        return { error: "User not found" } unless user

        start_date = days_back.days.ago
        events = user.growth_events.where('date >= ?', start_date).order(:date)

        {
          user_name: user.name,
          period: "#{days_back} days",
          total_events: events.count,
          events: events.map do |event|
            {
              date: event.date,
              title: event.title,
              description: event.description,
              privacy_level: event.privacy_level,
              tags: event.tags.pluck(:name)
            }
          end
        }
      end
    end

    module KnowledgeGraphAnalyzer
      extend self

      def self.included(base)
        base.class_eval do
          function(
            :analyze_knowledge_connections,
            "Analyze connections in the knowledge graph",
            node_id: { type: "string", description: "Knowledge node ID to analyze", required: false },
            depth: { type: "integer", default: 2, description: "Connection depth to analyze" }
          ) do |params|
            KnowledgeGraphAnalyzer.analyze_connections(params[:node_id], params[:depth])
          end

          function(
            :find_knowledge_gaps,
            "Identify gaps in the knowledge graph",
            user_id: { type: "string", description: "User ID to analyze gaps for", required: false }
          ) do |params|
            KnowledgeGraphAnalyzer.find_gaps(params[:user_id])
          end

          function(
            :suggest_connections,
            "Suggest new connections between knowledge nodes",
            limit: { type: "integer", default: 5, description: "Maximum suggestions to return" }
          ) do |params|
            KnowledgeGraphAnalyzer.suggest_connections(params[:limit])
          end
        end
      end

      def analyze_connections(node_id = nil, depth = 2)
        if node_id
          node = KnowledgeNode.find_by(id: node_id)
          return { error: "Knowledge node not found" } unless node

          connections = analyze_node_connections(node, depth)
          {
            node_title: node.title,
            direct_connections: connections[:direct],
            indirect_connections: connections[:indirect],
            connection_strength: calculate_connection_strength(node)
          }
        else
          # Analyze entire graph
          nodes = KnowledgeNode.includes(:knowledge_node_connections)
          total_nodes = nodes.count
          total_connections = KnowledgeNodeConnection.count / 2 # Bidirectional

          {
            total_nodes: total_nodes,
            total_connections: total_connections,
            density: total_connections.to_f / (total_nodes * (total_nodes - 1) / 2),
            most_connected: nodes.joins(:knowledge_node_connections)
                                .group('knowledge_nodes.id')
                                .order('COUNT(knowledge_node_connections.id) DESC')
                                .limit(5)
                                .pluck(:title, 'COUNT(knowledge_node_connections.id)')
          }
        end
      end

      def find_gaps(user_id = nil)
        if user_id
          user = User.find_by(id: user_id)
          return { error: "User not found" } unless user

          user_nodes = user.user_skills.includes(:knowledge_node).map(&:knowledge_node)
          all_nodes = KnowledgeNode.all

          gaps = all_nodes - user_nodes
          {
            user_name: user.name,
            total_gaps: gaps.count,
            suggested_learning: gaps.first(5).map do |node|
              {
                title: node.title,
                description: node.description,
                connections: node.knowledge_node_connections.count
              }
            end
          }
        else
          # Find isolated nodes
          isolated = KnowledgeNode.left_joins(:knowledge_node_connections)
                                  .where(knowledge_node_connections: { id: nil })

          {
            isolated_nodes: isolated.count,
            nodes: isolated.limit(10).map do |node|
              {
                title: node.title,
                description: node.description,
                owner: node.user.name
              }
            end
          }
        end
      end

      def suggest_connections(limit = 5)
        # Find nodes with similar descriptions or titles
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

        suggestions.sort_by { |s| -s[:similarity_score] }.first(limit)
      end

      private

      def analyze_node_connections(node, depth)
        direct = node.connected_nodes.map do |connected|
          {
            id: connected.id,
            title: connected.title,
            description: connected.description
          }
        end

        indirect = []
        if depth > 1
          node.connected_nodes.each do |connected|
            connected.connected_nodes.where.not(id: node.id).each do |indirect_node|
              unless direct.any? { |d| d[:id] == indirect_node.id }
                indirect << {
                  id: indirect_node.id,
                  title: indirect_node.title,
                  via: connected.title
                }
              end
            end
          end
        end

        { direct: direct, indirect: indirect.uniq { |n| n[:id] } }
      end

      def calculate_connection_strength(node)
        connections = node.knowledge_node_connections.count
        max_possible = KnowledgeNode.count - 1
        connections.to_f / max_possible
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

    module RecommendationEngine
      extend self

      def self.included(base)
        base.class_eval do
          function(
            :generate_learning_path,
            "Generate a personalized learning path for a user",
            user_id: { type: "string", description: "User ID" },
            target_skill: { type: "string", description: "Target knowledge node title", required: false },
            max_steps: { type: "integer", default: 5, description: "Maximum steps in the path" }
          ) do |params|
            RecommendationEngine.generate_learning_path(
              params[:user_id],
              params[:target_skill],
              params[:max_steps]
            )
          end

          function(
            :find_mentorship_opportunities,
            "Find mentorship opportunities between users",
            user_id: { type: "string", description: "User ID looking for mentorship", required: false }
          ) do |params|
            RecommendationEngine.find_mentorship_opportunities(params[:user_id])
          end
        end
      end

      def generate_learning_path(user_id, target_skill = nil, max_steps = 5)
        user = User.find_by(id: user_id)
        return { error: "User not found" } unless user

        current_skills = user.user_skills.includes(:knowledge_node)

        if target_skill
          target_node = KnowledgeNode.find_by(title: target_skill)
          return { error: "Target skill not found" } unless target_node

          path = build_path_to_target(user, target_node, max_steps)
        else
          path = build_general_learning_path(user, max_steps)
        end

        {
          user_name: user.name,
          target_skill: target_skill,
          current_level: current_skills.find_by(knowledge_node: target_node)&.level || 0,
          learning_path: path
        }
      end

      def find_mentorship_opportunities(user_id = nil)
        if user_id
          user = User.find_by(id: user_id)
          return { error: "User not found" } unless user

          # Find users who could mentor this user
          user_skills = user.user_skills.includes(:knowledge_node)
          learning_areas = user_skills.where('level <= ?', 2)

          mentors = []
          learning_areas.each do |skill|
            potential_mentors = UserSkill.where(knowledge_node: skill.knowledge_node)
                                        .where('level >= ?', 4)
                                        .where.not(user: user)
                                        .includes(:user)

            potential_mentors.each do |mentor_skill|
              mentors << {
                mentor: mentor_skill.user.name,
                skill: skill.knowledge_node.title,
                mentor_level: mentor_skill.level,
                user_level: skill.level,
                potential_impact: mentor_skill.level - skill.level
              }
            end
          end

          {
            user_name: user.name,
            mentorship_opportunities: mentors.sort_by { |m| -m[:potential_impact] }.first(5)
          }
        else
          # Find all potential mentorship pairs
          high_skill_users = UserSkill.where('level >= ?', 4).includes(:user, :knowledge_node)
          low_skill_users = UserSkill.where('level <= ?', 2).includes(:user, :knowledge_node)

          pairs = []
          high_skill_users.each do |mentor_skill|
            matching_learners = low_skill_users.where(knowledge_node: mentor_skill.knowledge_node)
                                              .where.not(user: mentor_skill.user)

            matching_learners.each do |learner_skill|
              pairs << {
                mentor: mentor_skill.user.name,
                learner: learner_skill.user.name,
                skill: mentor_skill.knowledge_node.title,
                level_gap: mentor_skill.level - learner_skill.level
              }
            end
          end

          {
            total_opportunities: pairs.count,
            top_matches: pairs.sort_by { |p| -p[:level_gap] }.first(10)
          }
        end
      end

      private

      def build_path_to_target(user, target_node, max_steps)
        current_skill = user.user_skills.find_by(knowledge_node: target_node)
        current_level = current_skill&.level || 0

        if current_level >= 5
          return [{ message: "You've already mastered this skill!" }]
        end

        # Find prerequisite skills through connections
        prerequisites = find_prerequisites(target_node, user)

        path = []
        prerequisites.first(max_steps - 1).each do |prereq|
          path << {
            step: path.length + 1,
            action: "Learn #{prereq[:title]}",
            description: prereq[:description],
            current_level: prereq[:current_level],
            target_level: prereq[:current_level] + 1,
            estimated_time: "#{(prereq[:current_level] + 1) * 2} weeks"
          }
        end

        # Add final step for target skill
        path << {
          step: path.length + 1,
          action: "Advance in #{target_node.title}",
          description: target_node.description,
          current_level: current_level,
          target_level: [current_level + 1, 5].min,
          estimated_time: "#{(current_level + 1) * 2} weeks"
        }

        path
      end

      def build_general_learning_path(user, max_steps)
        recommendations = RecommendationService.generate_for_user(user)
        learning_recs = recommendations.select { |r| r.type == "learning" }

        path = []
        learning_recs.first(max_steps).each_with_index do |rec, index|
          path << {
            step: index + 1,
            action: rec.title,
            description: rec.description,
            confidence: rec.confidence_score,
            reasoning: rec.reasoning
          }
        end

        path
      end

      def find_prerequisites(target_node, user)
        # Find connected nodes that user has lower skills in
        connected_nodes = target_node.connected_nodes
        user_skills = user.user_skills.includes(:knowledge_node).index_by(&:knowledge_node_id)

        prerequisites = connected_nodes.map do |node|
          current_skill = user_skills[node.id]
          {
            title: node.title,
            description: node.description,
            current_level: current_skill&.level || 0
          }
        end

        # Sort by current level (lowest first - biggest gaps)
        prerequisites.sort_by { |p| p[:current_level] }
      end
    end
  end
end
