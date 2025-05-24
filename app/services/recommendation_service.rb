# typed: true
class RecommendationService
  extend T::Sig

  RECOMMENDATION_TYPES = T.let(%w[learning teaching connection].freeze, T::Array[String])

  sig { params(user: User).returns(T::Array[Recommendation]) }
  def self.generate_for_user(user)
    recommendations = []

    # Generate learning recommendations
    recommendations.concat(generate_learning_recommendations(user))

    # Generate teaching opportunities
    recommendations.concat(generate_teaching_recommendations(user))

    # Generate connection recommendations
    recommendations.concat(generate_connection_recommendations(user))

    # Sort by confidence score (highest first)
    recommendations.sort_by(&:confidence_score).reverse
  end

  private

  sig { params(user: User).returns(T::Array[Recommendation]) }
  def self.generate_learning_recommendations(user)
    recommendations = []
    user_skill_nodes = user.user_skills.includes(:knowledge_node).map(&:knowledge_node)

    # Find knowledge nodes user doesn't have skills in
    available_nodes = KnowledgeNode.where.not(id: user_skill_nodes.map(&:id))

    available_nodes.each do |node|
      # Calculate confidence based on related nodes user already knows
      connected_nodes = node.connected_nodes.where(id: user_skill_nodes.map(&:id))
      confidence = connected_nodes.count > 0 ? [connected_nodes.count * 0.3, 1.0].min : 0.2

      reasoning = if connected_nodes.any?
        "You have skills in related areas: #{connected_nodes.pluck(:title).join(', ')}"
      else
        "This could be a valuable new skill area to explore"
      end

      recommendations << Recommendation.new(
        type: "learning",
        title: "Learn #{node.title}",
        description: "Expand your knowledge in #{node.title}. #{node.description}",
        knowledge_node: node,
        target_user: nil,
        confidence_score: confidence,
        reasoning: reasoning
      )
    end

    recommendations
  end

  sig { params(user: User).returns(T::Array[Recommendation]) }
  def self.generate_teaching_recommendations(user)
    recommendations = []

    # Find areas where user has high skill levels
    high_skill_areas = user.user_skills.where('level >= ?', 4).includes(:knowledge_node)

    high_skill_areas.each do |user_skill|
      node = user_skill.knowledge_node

      # Find users who could benefit from learning this skill
      # Look for users who either don't have this skill or have low levels
      learners_with_skill = User.joins(:user_skills)
                               .where.not(id: user.id)
                               .where(user_skills: { knowledge_node_id: node.id, level: [1, 2] })
                               .limit(3)

      # Also consider users who don't have this skill at all
      users_without_skill = User.where.not(id: user.id)
                               .where.not(id: UserSkill.where(knowledge_node_id: node.id).select(:user_id))
                               .limit(3)

      total_learners = learners_with_skill.count + users_without_skill.count

      if total_learners > 0
        confidence = (user_skill.level - 2) * 0.25  # Scale 4-5 level to 0.5-0.75

        recommendations << Recommendation.new(
          type: "teaching",
          title: "Teach #{node.title}",
          description: "Share your expertise in #{node.title} with others who are learning",
          knowledge_node: node,
          target_user: nil,
          confidence_score: confidence,
          reasoning: "You have a level #{user_skill.level} skill in this area, and #{total_learners} users could benefit from your knowledge"
        )
      end
    end

    recommendations
  end

  sig { params(user: User).returns(T::Array[Recommendation]) }
  def self.generate_connection_recommendations(user)
    recommendations = []
    user_skill_nodes = user.user_skills.includes(:knowledge_node).map(&:knowledge_node)

    # Find users with complementary skills
    User.joins(:user_skills)
        .where.not(id: user.id)
        .includes(user_skills: :knowledge_node)
        .group('users.id')
        .having('COUNT(user_skills.id) > 0')
        .limit(10)
        .each do |other_user|

      # Calculate overlap and complementarity
      other_skill_nodes = other_user.user_skills.map(&:knowledge_node)
      overlap = (user_skill_nodes & other_skill_nodes).size
      complementary = (other_skill_nodes - user_skill_nodes).size

      if complementary > 0 && overlap > 0
        confidence = [(overlap * 0.2 + complementary * 0.1), 1.0].min

        complementary_skills = (other_skill_nodes - user_skill_nodes).map(&:title).first(3)

        recommendations << Recommendation.new(
          type: "connection",
          title: "Connect with #{other_user.name}",
          description: "#{other_user.name} has complementary skills that could benefit your learning",
          knowledge_node: nil,
          target_user: other_user,
          confidence_score: confidence,
          reasoning: "You share #{overlap} skill areas and they have expertise in: #{complementary_skills.join(', ')}"
        )
      end
    end

    recommendations
  end
end

# Value object for recommendations
class Recommendation
  extend T::Sig

  attr_accessor :type, :title, :description, :knowledge_node, :target_user, :confidence_score, :reasoning

  sig do
    params(
      type: String,
      title: String,
      description: String,
      knowledge_node: T.nilable(KnowledgeNode),
      target_user: T.nilable(User),
      confidence_score: Float,
      reasoning: T.nilable(String)
    ).void
  end
  def initialize(type:, title:, description:, knowledge_node:, target_user:, confidence_score:, reasoning:)
    @type = type
    @title = title
    @description = description
    @knowledge_node = knowledge_node
    @target_user = target_user
    @confidence_score = confidence_score
    @reasoning = reasoning
  end
end
