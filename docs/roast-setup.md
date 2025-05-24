# Growth Atlas - Roast Setup Guide

## What is Roast?

[Roast](https://github.com/Shopify/roast) is a tool from Shopify for structured AI workflows. For Growth Atlas, we'll use Roast to:

1. Create reliable, deterministic tests
2. Define AI-powered workflows for analysis and suggestions
3. Ensure consistent behavior across the application
4. Optimize test suite performance

## Installation

Add Roast to your Gemfile:

```ruby
gem 'roast-ai'
```

Then run:

```bash
bundle install
```

## Configuration

### Directory Structure

Create the following directory structure for Roast workflows:

```
.roast/
  ├── initializers/
  │   ├── logging.rb
  │   ├── metrics.rb
  │   └── tools/
  │       ├── growth_analyzer.rb
  │       └── knowledge_graph.rb
  ├── workflows/
  │   ├── model_validation/
  │   │   ├── growth_event_validation.yml
  │   │   └── knowledge_node_validation.yml
  │   ├── suggestions/
  │   │   ├── learning_opportunities.yml
  │   │   └── teaching_opportunities.yml
  │   └── test_helpers/
  │       ├── setup_test_data.yml
  │       └── clean_test_data.yml
```

### Basic Configuration

Create a `.roast.yml` file in the project root:

```yaml
# .roast.yml
default:
  api_provider: openai
  model: gpt-4o
  parallel: true
  log_level: info
  instrumentation: true

development:
  api_provider: openai
  model: gpt-4o
  parallel: false
  log_level: debug
  instrumentation: true

test:
  api_provider: openai
  model: gpt-4o
  parallel: true
  log_level: info
  instrumentation: false
  test_mode: true
```

## Creating Workflows

### Basic Workflow Structure

Each workflow is defined in a YAML file with the following structure:

```yaml
name: "Example Workflow"
description: "This is an example workflow for Roast"
model: gpt-4o # Override the default model if needed

steps:
  first_step:
    prompt: |
      Analyze the following data and provide insights.
      {{data}}
    output: steps/first_step/output.txt

  second_step:
    prompt: |
      Based on the analysis from the previous step, make recommendations.
      Previous analysis: {{workflow.first_step.response}}
    output: steps/second_step/output.txt
```

### Testing Model Validations

Example workflow for testing model validations:

```yaml
# .roast/workflows/model_validation/growth_event_validation.yml
name: "GrowthEvent Validation Test"
description: "Validates GrowthEvent model constraints"

steps:
  validate_presence:
    prompt: |
      Test that a GrowthEvent requires a title and date.

      Create test data:
      1. A GrowthEvent without a title
      2. A GrowthEvent without a date
      3. A valid GrowthEvent with all required fields

      Verify that:
      - The first two cases fail validation
      - The third case passes validation
    output: steps/validate_presence/output.txt

  validate_associations:
    prompt: |
      Test that a GrowthEvent belongs to a User and can have many Tags.

      Create test data:
      1. A GrowthEvent without a User
      2. A GrowthEvent with a User and multiple Tags

      Verify that:
      - The first case fails validation
      - The second case passes validation and correctly associates Tags
    output: steps/validate_associations/output.txt
```

## Custom Tools for Growth Atlas

### Knowledge Graph Tool

Example custom tool for knowledge graph operations:

```ruby
# .roast/initializers/tools/knowledge_graph.rb
module GrowthAtlas
  module Tools
    module KnowledgeGraph
      extend self

      def self.included(base)
        base.class_eval do
          function(
            :analyze_knowledge_graph,
            "Analyze the knowledge graph for gaps and learning opportunities",
            user_id: { type: "string", description: "The ID of the user to analyze" },
            include_group: { type: "boolean", description: "Include group knowledge", default: false }
          ) do |params|
            KnowledgeGraph.analyze(params[:user_id], params[:include_group])
          end
        end
      end

      def analyze(user_id, include_group = false)
        Roast::Helpers::Logger.info("🔍 Analyzing knowledge graph for user: #{user_id}\n")

        # Implementation would go here
        # This is just a placeholder for the documentation
        {
          user_id: user_id,
          include_group: include_group,
          gaps: ["Example Gap 1", "Example Gap 2"],
          opportunities: ["Opportunity 1", "Opportunity 2"]
        }.to_json
      rescue StandardError => e
        "Error analyzing knowledge graph: #{e.message}".tap do |error_message|
          Roast::Helpers::Logger.error(error_message + "\n")
        end
      end
    end
  end
end
```

## Running Roast Workflows

### Command Line

Run a specific workflow:

```bash
roast run .roast/workflows/model_validation/growth_event_validation.yml
```

Run all workflows in a directory:

```bash
roast run .roast/workflows/model_validation/
```

### Integration with RSpec

Create a helper file to integrate Roast with RSpec:

```ruby
# spec/support/roast_helper.rb
require 'roast'

module RoastHelper
  def run_roast_workflow(workflow_path, params = {})
    result = Roast::Runner.new(workflow_path, params).run
    expect(result.success?).to be true
    result
  end
end

RSpec.configure do |config|
  config.include RoastHelper
end
```

Use in tests:

```ruby
# spec/models/growth_event_spec.rb
require 'rails_helper'

RSpec.describe GrowthEvent, type: :model do
  it "validates required fields and associations" do
    result = run_roast_workflow('.roast/workflows/model_validation/growth_event_validation.yml')
    expect(result.output['validation_success']).to be true
  end
end
```

## Monitoring and Debugging

### Logging

Logs are written to `log/roast.log` by default. Configure logging level in `.roast.yml`.

### Instrumentation

Roast provides instrumentation via ActiveSupport::Notifications. Set up custom subscribers for monitoring:

```ruby
# .roast/initializers/metrics.rb
ActiveSupport::Notifications.subscribe("roast.workflow.run") do |*args|
  event = ActiveSupport::Notifications::Event.new(*args)
  puts "Workflow #{event.payload[:name]} completed in #{event.duration.round(2)}ms"
end
```

## Best Practices for Growth Atlas

1. **Write Atomic Workflows**: Each workflow should test one specific feature or functionality
2. **Use Templates**: Leverage ERB templates for dynamic output
3. **Mock External Services**: Use mocks for external services in test workflows
4. **Version Control Workflows**: Include Roast workflows in version control
5. **Consistent Naming**: Use consistent naming for workflows and steps
6. **Parallel Execution**: Enable parallel execution for faster test runs
7. **Custom Tools**: Create custom tools for Growth Atlas-specific operations
