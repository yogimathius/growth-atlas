# typed: true
require 'rails_helper'

RSpec.describe LearningPathTool, type: :model do
  let!(:user) { create(:user, name: "Test User") }
  let!(:mentor_user) { create(:user, name: "Mentor User") }
  let!(:ruby_node) { create(:knowledge_node, title: "Ruby", description: "Programming language") }
  let!(:rails_node) { create(:knowledge_node, title: "Rails", description: "Web framework") }
  let!(:user_skill) { create(:user_skill, user: user, knowledge_node: ruby_node, level: 2) }
  let!(:mentor_skill) { create(:user_skill, user: mentor_user, knowledge_node: ruby_node, level: 5) }
  let!(:teaching_skill) { create(:user_skill, user: user, knowledge_node: rails_node, level: 4) }

  describe '#call' do
    context 'with learning_path action' do
      it 'generates a general learning path' do
        result = LearningPathTool.new.call(
          user_id: user.id.to_s,
          action: 'learning_path'
        )

        expect(result).to include("# Personalized Learning Path: Test User")
        expect(result).to include("## Recommended Learning Path")
      end

      it 'generates a targeted learning path for specific skill' do
        result = LearningPathTool.new.call(
          user_id: user.id.to_s,
          target_skill: "Ruby",
          action: 'learning_path'
        )

        expect(result).to include("## Target Skill: Ruby")
        expect(result).to include("Current Level: 2/5")
        expect(result).to include("## Learning Path")
      end

      it 'returns error for non-existent target skill' do
        result = LearningPathTool.new.call(
          user_id: user.id.to_s,
          target_skill: "Non-existent Skill",
          action: 'learning_path'
        )

        expect(result).to eq("Error: Target skill 'Non-existent Skill' not found")
      end
    end

    context 'with mentorship action' do
      it 'finds mentorship opportunities' do
        result = LearningPathTool.new.call(
          user_id: user.id.to_s,
          action: 'mentorship'
        )

        expect(result).to include("# Mentorship Opportunities: Test User")
        expect(result).to include("## Areas Where You Could Benefit from Mentorship")
        expect(result).to include("Ruby Mentorship")
        expect(result).to include("Mentor User")
      end

      it 'shows guidance for users with strong skills' do
        strong_user = create(:user, name: "Strong User")
        create(:user_skill, user: strong_user, knowledge_node: ruby_node, level: 5)
        create(:user_skill, user: strong_user, knowledge_node: rails_node, level: 5)

        result = LearningPathTool.new.call(
          user_id: strong_user.id.to_s,
          action: 'mentorship'
        )

        expect(result).to include("## Current Status")
        expect(result).to include("You have strong skills across most areas!")
      end
    end

    context 'with teaching_opportunities action' do
      it 'finds teaching opportunities for high-level skills' do
        result = LearningPathTool.new.call(
          user_id: user.id.to_s,
          action: 'teaching_opportunities'
        )

        expect(result).to include("# Teaching Opportunities: Test User")
        expect(result).to include("## Skills You Could Teach (Level 4+)")
        expect(result).to include("Rails")
        expect(result).to include("Your Level: 4/5")
      end

      it 'suggests development for users without teaching-level skills' do
        beginner_user = create(:user, name: "Beginner User")
        create(:user_skill, user: beginner_user, knowledge_node: ruby_node, level: 2)

        result = LearningPathTool.new.call(
          user_id: beginner_user.id.to_s,
          action: 'teaching_opportunities'
        )

        expect(result).to include("## Development Focus")
        expect(result).to include("Consider developing your skills further")
      end
    end

    context 'with invalid parameters' do
      it 'returns error for non-existent user' do
        result = LearningPathTool.new.call(
          user_id: '999',
          action: 'learning_path'
        )

        expect(result).to eq("Error: User not found")
      end

      it 'returns error for invalid action' do
        result = LearningPathTool.new.call(
          user_id: user.id.to_s,
          action: 'invalid_action'
        )

        expect(result).to include("Error: Invalid action")
      end
    end
  end
end
