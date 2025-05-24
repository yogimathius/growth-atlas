# typed: true
# MCP Tool for generating learning paths and mentorship opportunities

class LearningPathTool < FastMcp::Tool
  description "Generate personalized learning paths and find mentorship opportunities"

  arguments do
    required(:user_id).filled(:string).description("ID of the user")
    optional(:target_skill).filled(:string).description("Target knowledge node title to learn")
    optional(:action).filled(:string).description("Action type: 'learning_path', 'mentorship', 'teaching_opportunities'")
    optional(:max_steps).filled(:integer).description("Maximum steps in learning path (default: 5)")
  end

  def call(user_id:, target_skill: nil, action: 'learning_path', max_steps: 5)
    user = User.find_by(id: user_id)
    return error_response("User not found") unless user

    case action
    when 'learning_path'
      generate_learning_path(user, target_skill, max_steps)
    when 'mentorship'
      find_mentorship_opportunities(user)
    when 'teaching_opportunities'
      find_teaching_opportunities(user)
    else
      error_response("Invalid action. Use: 'learning_path', 'mentorship', or 'teaching_opportunities'")
    end
  end

  private

  def error_response(message)
    "Error: #{message}"
  end

  def generate_learning_path(user, target_skill, max_steps)
    current_skills = user.user_skills.includes(:knowledge_node)

    output = []
    output << "# Personalized Learning Path: #{user.name}"
    output << ""

    if target_skill
      target_node = KnowledgeNode.find_by(title: target_skill)
      unless target_node
        return error_response("Target skill '#{target_skill}' not found")
      end

      path = build_path_to_target(user, target_node, max_steps)
      current_skill = current_skills.find_by(knowledge_node: target_node)
      current_level = current_skill&.level || 0

      output << "## Target Skill: #{target_skill}"
      output << "- **Current Level**: #{current_level}/5"
      output << "- **Goal**: #{target_level_description(current_level + 1)}"
      output << ""
      output << "## Learning Path"
    else
      path = build_general_learning_path(user, max_steps)
      output << "## Recommended Learning Path"
      output << "*Based on your current skills and knowledge graph analysis*"
      output << ""
    end

    if path.any?
      path.each_with_index do |step, index|
        output << "### Step #{index + 1}: #{step[:action]}"
        output << step[:description]

        if step[:current_level] && step[:target_level]
          output << "- **Current Level**: #{step[:current_level]}/5"
          output << "- **Target Level**: #{step[:target_level]}/5"
        end

        if step[:estimated_time]
          output << "- **Estimated Time**: #{step[:estimated_time]}"
        end

        if step[:confidence]
          output << "- **Confidence**: #{(step[:confidence] * 100).round}%"
        end

        if step[:reasoning]
          output << "- **Why**: #{step[:reasoning]}"
        end

        output << ""
      end
    else
      output << "No specific learning path generated. Consider exploring new knowledge areas or deepening existing skills."
    end

    # Add recommendations based on current skills
    recommendations = RecommendationService.generate_for_user(user)
    learning_recs = recommendations.select { |r| r.type == "learning" }.first(3)

    if learning_recs.any?
      output << "## Additional Recommendations"
      learning_recs.each do |rec|
        output << "- **#{rec.title}** (#{(rec.confidence_score * 100).round}% confidence)"
        output << "  #{rec.description}"
        output << "  *#{rec.reasoning}*"
        output << ""
      end
    end

    output.join("\n")
  end

  def find_mentorship_opportunities(user)
    user_skills = user.user_skills.includes(:knowledge_node)
    learning_areas = user_skills.where('level <= ?', 2)

    output = []
    output << "# Mentorship Opportunities: #{user.name}"
    output << ""

    if learning_areas.any?
      output << "## Areas Where You Could Benefit from Mentorship"
      output << ""

      mentorship_opportunities = []

      learning_areas.each do |skill|
        potential_mentors = UserSkill.where(knowledge_node: skill.knowledge_node)
                                   .where('level >= ?', 4)
                                   .where.not(user: user)
                                   .includes(:user)

        potential_mentors.each do |mentor_skill|
          mentorship_opportunities << {
            mentor: mentor_skill.user,
            skill: skill.knowledge_node,
            mentor_level: mentor_skill.level,
            user_level: skill.level,
            impact: mentor_skill.level - skill.level
          }
        end
      end

      if mentorship_opportunities.any?
        # Sort by potential impact
        mentorship_opportunities.sort_by! { |opp| -opp[:impact] }

        mentorship_opportunities.first(5).each_with_index do |opp, index|
          output << "### #{index + 1}. #{opp[:skill].title} Mentorship"
          output << "- **Potential Mentor**: #{opp[:mentor].name}"
          output << "- **Mentor's Level**: #{opp[:mentor_level]}/5"
          output << "- **Your Level**: #{opp[:user_level]}/5"
          output << "- **Potential Growth**: +#{opp[:impact]} levels"
          output << "- **Skill Description**: #{opp[:skill].description}"
          output << ""
        end

        output << "## How to Approach Mentors"
        output << "1. **Be Specific**: Mention the specific skill you want to learn"
        output << "2. **Show Initiative**: Demonstrate what you've already learned"
        output << "3. **Respect Their Time**: Suggest specific, time-bounded help"
        output << "4. **Offer Value**: Consider what you might offer in return"
      else
        output << "No specific mentorship opportunities found. Consider:"
        output << "- Reaching out to the community for general guidance"
        output << "- Looking for mentors in adjacent skill areas"
        output << "- Focusing on self-directed learning for now"
      end
    else
      output << "## Current Status"
      output << "You have strong skills across most areas! Consider:"
      output << "- **Mentoring Others**: Share your expertise with learners"
      output << "- **Advanced Learning**: Explore cutting-edge topics in your field"
      output << "- **Cross-Disciplinary Growth**: Branch into related fields"
    end

    output.join("\n")
  end

  def find_teaching_opportunities(user)
    high_skill_areas = user.user_skills.where('level >= ?', 4).includes(:knowledge_node)

    output = []
    output << "# Teaching Opportunities: #{user.name}"
    output << ""

    if high_skill_areas.any?
      output << "## Skills You Could Teach (Level 4+)"
      output << ""

      teaching_opportunities = []

      high_skill_areas.each do |user_skill|
        node = user_skill.knowledge_node

        # Find users who could benefit
        learners_with_skill = User.joins(:user_skills)
                                 .where.not(id: user.id)
                                 .where(user_skills: { knowledge_node_id: node.id, level: [1, 2] })

        users_without_skill = User.where.not(id: user.id)
                                 .where.not(id: UserSkill.where(knowledge_node_id: node.id).select(:user_id))

        total_learners = learners_with_skill.count + users_without_skill.count

        if total_learners > 0
          teaching_opportunities << {
            skill: node,
            user_level: user_skill.level,
            spike_rating: user_skill.spike_rating,
            potential_learners: total_learners,
            beginners: learners_with_skill.count,
            new_learners: users_without_skill.count
          }
        end
      end

      if teaching_opportunities.any?
        # Sort by combination of skill level and potential impact
        teaching_opportunities.sort_by! { |opp| -(opp[:user_level] * opp[:potential_learners]) }

        teaching_opportunities.each_with_index do |opp, index|
          output << "### #{index + 1}. #{opp[:skill].title}"
          output << "- **Your Level**: #{opp[:user_level]}/5"
          if opp[:spike_rating]
            output << "- **Your Spike Rating**: #{opp[:spike_rating]}"
          end
          output << "- **Potential Learners**: #{opp[:potential_learners]} people"
          output << "  - #{opp[:beginners]} beginners (levels 1-2)"
          output << "  - #{opp[:new_learners]} completely new to this skill"
          output << "- **Description**: #{opp[:skill].description}"

          # Calculate teaching readiness
          readiness = calculate_teaching_readiness(opp[:user_level], opp[:spike_rating])
          output << "- **Teaching Readiness**: #{readiness}"
          output << ""
        end

        output << "## Teaching Tips"
        output << "1. **Start Small**: Begin with one-on-one mentoring or small groups"
        output << "2. **Prepare Materials**: Create simple guides or examples"
        output << "3. **Be Patient**: Remember your own learning journey"
        output << "4. **Stay Current**: Keep learning to stay ahead of your students"
        output << "5. **Get Feedback**: Ask learners what's working and what isn't"
      else
        output << "No specific teaching opportunities found based on current learner needs."
      end
    else
      output << "## Development Focus"
      output << "Consider developing your skills further before teaching:"
      output << "- Aim for level 4+ in areas you're passionate about"
      output << "- Practice explaining concepts to solidify your understanding"
      output << "- Learn from other experts in your field"
    end

    output.join("\n")
  end

  def build_path_to_target(user, target_node, max_steps)
    current_skill = user.user_skills.find_by(knowledge_node: target_node)
    current_level = current_skill&.level || 0

    if current_level >= 5
      return [{ message: "You've already mastered this skill!" }]
    end

    # Find prerequisite skills through connections
    prerequisites = find_prerequisites(target_node, user)

    path = []

    # Add prerequisite learning steps
    prerequisites.first(max_steps - 1).each do |prereq|
      path << {
        action: "Strengthen #{prereq[:title]}",
        description: "Improve your #{prereq[:title]} skills to support learning #{target_node.title}. #{prereq[:description]}",
        current_level: prereq[:current_level],
        target_level: prereq[:current_level] + 1,
        estimated_time: "#{(prereq[:current_level] + 1) * 2} weeks"
      }
    end

    # Add target skill step
    path << {
      action: "Advance in #{target_node.title}",
      description: "Focus on #{target_node.title}. #{target_node.description}",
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
        action: rec.title,
        description: rec.description,
        confidence: rec.confidence_score,
        reasoning: rec.reasoning
      }
    end

    path
  end

  def find_prerequisites(target_node, user)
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

  def target_level_description(level)
    descriptions = {
      1 => "Basic understanding and awareness",
      2 => "Can use with guidance and practice",
      3 => "Comfortable independent use",
      4 => "Advanced skills, can help others",
      5 => "Expert level, can teach and innovate"
    }
    descriptions[level] || "Advanced mastery"
  end

  def calculate_teaching_readiness(level, spike_rating)
    base_readiness = case level
    when 4
      "Ready to mentor"
    when 5
      "Ready to teach"
    else
      "Develop more first"
    end

    if spike_rating && spike_rating > 0.8
      "#{base_readiness} (High potential)"
    elsif spike_rating && spike_rating > 0.6
      "#{base_readiness} (Good potential)"
    else
      base_readiness
    end
  end
end
