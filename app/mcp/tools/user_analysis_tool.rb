# typed: true
# MCP Tool for analyzing user skills and generating recommendations

class UserAnalysisTool < FastMcp::Tool
  description "Analyze a user's skill profile and generate personalized recommendations"

  arguments do
    required(:user_id).filled(:string).description("ID of the user to analyze")
    optional(:include_recommendations).filled(:bool).description("Include AI-generated recommendations")
    optional(:days_back).filled(:integer).description("Number of days to look back for growth events")
  end

  def call(user_id:, include_recommendations: true, days_back: 30)
    user = User.find_by(id: user_id)
    return error_response("User not found") unless user

    # Get user's skills
    skills = user.user_skills.includes(:knowledge_node)

    # Get recent growth events
    start_date = days_back.days.ago
    recent_events = user.growth_events.where('date >= ?', start_date).order(:date)

    # Basic analysis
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
      end,
      recent_activity: {
        period: "#{days_back} days",
        total_events: recent_events.count,
        events: recent_events.map do |event|
          {
            date: event.date,
            title: event.title,
            tags: event.tags.pluck(:name)
          }
        end
      }
    }

    # Add recommendations if requested
    if include_recommendations
      recommendations = RecommendationService.generate_for_user(user)
      analysis[:recommendations] = recommendations.map do |rec|
        {
          type: rec.type,
          title: rec.title,
          description: rec.description,
          confidence: rec.confidence_score,
          reasoning: rec.reasoning
        }
      end
    end

    format_response(analysis)
  end

  private

  def error_response(message)
    "Error: #{message}"
  end

  def format_response(analysis)
    output = []
    output << "# User Analysis: #{analysis[:user_name]}"
    output << ""
    output << "## Skill Overview"
    output << "- Total Skills: #{analysis[:total_skills]}"

    if analysis[:skill_breakdown].any?
      output << "- Skill Distribution:"
      analysis[:skill_breakdown].each do |level, count|
        output << "  - Level #{level}: #{count} skills"
      end
    end

    if analysis[:top_skills].any?
      output << ""
      output << "## Top Skills (Level 4+)"
      analysis[:top_skills].each do |skill|
        output << "- #{skill[:knowledge_node]} (Level #{skill[:level]}, Spike: #{skill[:spike_rating]})"
      end
    end

    if analysis[:learning_areas].any?
      output << ""
      output << "## Learning Areas (Level 1-2)"
      analysis[:learning_areas].each do |skill|
        output << "- #{skill[:knowledge_node]} (Level #{skill[:level]}, Potential: #{skill[:potential]})"
      end
    end

    output << ""
    output << "## Recent Activity (#{analysis[:recent_activity][:period]})"
    output << "- Total Events: #{analysis[:recent_activity][:total_events]}"

    if analysis[:recent_activity][:events].any?
      output << "- Recent Events:"
      analysis[:recent_activity][:events].first(5).each do |event|
        tags_text = event[:tags].any? ? " [#{event[:tags].join(', ')}]" : ""
        output << "  - #{event[:date]}: #{event[:title]}#{tags_text}"
      end
    end

    if analysis[:recommendations]
      output << ""
      output << "## Recommendations"
      analysis[:recommendations].group_by { |r| r[:type] }.each do |type, recs|
        output << "### #{type.capitalize} Recommendations"
        recs.first(3).each do |rec|
          output << "- **#{rec[:title]}** (#{(rec[:confidence] * 100).round}% confidence)"
          output << "  #{rec[:description]}"
          output << "  *#{rec[:reasoning]}*" if rec[:reasoning]
          output << ""
        end
      end
    end

    output.join("\n")
  end
end
