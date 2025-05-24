# typed: true
require 'rails_helper'

RSpec.describe UserAnalysisTool, type: :model do
  let!(:user) { create(:user, name: "Test User") }
  let!(:knowledge_node1) { create(:knowledge_node, title: "Ruby", description: "Programming language") }
  let!(:knowledge_node2) { create(:knowledge_node, title: "Rails", description: "Web framework") }
  let!(:user_skill1) { create(:user_skill, user: user, knowledge_node: knowledge_node1, level: 4, spike_rating: 0.8) }
  let!(:user_skill2) { create(:user_skill, user: user, knowledge_node: knowledge_node2, level: 2, spike_rating: 0.6) }
  let!(:growth_event) { create(:growth_event, user: user, title: "Completed Ruby Course", date: 2.days.ago) }

  describe '#call' do
    context 'with valid user_id' do
      it 'returns comprehensive user analysis' do
        result = UserAnalysisTool.new.call(user_id: user.id.to_s)

        expect(result).to include("# User Analysis: Test User")
        expect(result).to include("## Skill Overview")
        expect(result).to include("Total Skills: 2")
        expect(result).to include("## Top Skills (Level 4+)")
        expect(result).to include("Ruby (Level 4")
        expect(result).to include("## Learning Areas (Level 1-2)")
        expect(result).to include("Rails (Level 2")
        expect(result).to include("## Recent Activity")
        expect(result).to include("Completed Ruby Course")
      end

      it 'includes recommendations when requested' do
        result = UserAnalysisTool.new.call(
          user_id: user.id.to_s,
          include_recommendations: true
        )

        expect(result).to include("## Recommendations")
      end

      it 'excludes recommendations when not requested' do
        result = UserAnalysisTool.new.call(
          user_id: user.id.to_s,
          include_recommendations: false
        )

        expect(result).not_to include("## Recommendations")
      end

      it 'respects days_back parameter' do
        old_event = create(:growth_event, user: user, title: "Old Event", date: 60.days.ago)

        result = UserAnalysisTool.new.call(
          user_id: user.id.to_s,
          days_back: 30
        )

        expect(result).to include("Completed Ruby Course")
        expect(result).not_to include("Old Event")
      end
    end

    context 'with invalid user_id' do
      it 'returns error message' do
        result = UserAnalysisTool.new.call(user_id: "999")

        expect(result).to eq("Error: User not found")
      end
    end
  end
end
