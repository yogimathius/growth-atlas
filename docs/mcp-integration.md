# Growth Atlas MCP Integration

## Overview

Growth Atlas includes a comprehensive Model Context Protocol (MCP) integration that allows AI models to analyze user skill profiles, knowledge graphs, and generate personalized learning recommendations. This integration uses the [fast-mcp](https://github.com/yjacquin/fast-mcp) Ruby gem to provide a clean, type-safe interface.

## Architecture

The MCP integration consists of three main components:

### 1. MCP Tools (`app/mcp/tools/`)

**UserAnalysisTool** - Analyzes user skills and generates recommendations

- Input: `user_id`, `include_recommendations`, `days_back`
- Output: Comprehensive user analysis with skill overview, top skills, learning areas, recent activity, and AI-generated recommendations

**KnowledgeGraphTool** - Analyzes knowledge graph structure and connections

- Input: `node_id`, `user_id`, `analysis_type`, `depth`
- Analysis types: `overview`, `connections`, `gaps`, `suggestions`
- Output: Graph statistics, connection analysis, knowledge gaps, or connection suggestions

**LearningPathTool** - Generates personalized learning paths and mentorship matching

- Input: `user_id`, `target_skill`, `action`, `max_steps`
- Actions: `learning_path`, `mentorship`, `teaching_opportunities`
- Output: Structured learning paths, mentorship opportunities, or teaching recommendations

### 2. MCP Server (`bin/mcp_server`)

A standalone server that:

- Connects to the Rails application via database
- Registers all MCP tools with the fast-mcp server
- Provides STDIO interface for MCP clients (like Claude Desktop)
- Handles tool execution and response formatting

### 3. Integration Layer

- Fast-MCP gem integration with Rails environment
- Automatic tool loading and registration
- Type-safe argument validation using Dry-Schema
- Consistent error handling and response formatting

## Features

### User Analysis

- **Skill Assessment**: Analyzes user's current skill levels across all knowledge areas
- **Learning Areas**: Identifies skills at beginner levels (1-2) for focused improvement
- **Top Skills**: Highlights advanced skills (4-5) for potential teaching opportunities
- **Recent Activity**: Tracks growth events and learning patterns
- **AI Recommendations**: Generates personalized suggestions using the RecommendationService

### Knowledge Graph Analysis

- **Graph Overview**: Provides statistics on nodes, connections, and graph density
- **Connection Analysis**: Deep-dive into specific node relationships and paths
- **Gap Analysis**: Identifies isolated nodes and missing connections
- **Smart Suggestions**: Recommends new connections based on content similarity
- **User-Specific Gaps**: Finds learning opportunities based on existing skills

### Learning Path Generation

- **Targeted Paths**: Creates step-by-step learning plans for specific skills
- **General Recommendations**: Suggests next learning steps based on current profile
- **Mentorship Matching**: Finds potential mentors for areas of weakness
- **Teaching Opportunities**: Identifies areas where users can mentor others
- **Time Estimation**: Provides realistic timelines for skill development

## Usage

### Starting the MCP Server

```bash
# In terminal 1: Start Rails (if needed for database access)
bundle exec rails server

# In terminal 2: Start MCP server
./bin/mcp_server
```

### Claude Desktop Configuration

Add to `~/.config/claude_desktop_config.json` (Linux) or `~/Library/Application Support/Claude/claude_desktop_config.json` (macOS):

```json
{
  "mcpServers": {
    "growth-atlas": {
      "command": "/path/to/growth-atlas/bin/mcp_server"
    }
  }
}
```

### Example Interactions

**Analyze a User's Skills:**

```
Please analyze user 7's skills and provide recommendations.
```

**Examine Knowledge Graph:**

```
Show me an overview of the knowledge graph structure and health.
```

**Generate Learning Path:**

```
Create a learning path for user 7 to improve their Ruby skills.
```

**Find Mentorship Opportunities:**

```
Find mentorship opportunities for user 8 in areas where they need improvement.
```

**Analyze Node Connections:**

```
Analyze the connections for the "Ruby on Rails" knowledge node.
```

## Testing

### Unit Tests

```bash
# Run MCP-specific tests
bundle exec rspec spec/mcp/

# Run all tests
bundle exec rspec
```

### Manual Testing

```bash
# Test tools directly
ruby test_mcp.rb
```

### Integration Testing with Claude

1. Start the MCP server: `./bin/mcp_server`
2. Open Claude Desktop
3. Try example interactions above

## Implementation Details

### Tool Architecture

Each MCP tool follows a consistent pattern:

```ruby
class ExampleTool < FastMcp::Tool
  description "Tool description for AI models"

  arguments do
    required(:param1).filled(:string).description("Parameter description")
    optional(:param2).filled(:bool).description("Optional parameter")
  end

  def call(param1:, param2: false)
    # Implementation
    format_response(data)
  end

  private

  def format_response(data)
    # Convert data to human-readable markdown
  end
end
```

### Error Handling

All tools include comprehensive error handling:

- Parameter validation via Dry-Schema
- Database record existence checks
- Graceful error messages for AI consumption
- Fallback responses for edge cases

### Performance Considerations

- **Eager Loading**: All database queries use `includes()` to prevent N+1 queries
- **Caching**: Expensive calculations are cached where appropriate
- **Pagination**: Large result sets are limited to prevent timeouts
- **Timeout Handling**: Long-running analyses have built-in limits

### Security

- **Input Validation**: All parameters are validated before processing
- **Access Control**: Tools respect existing Rails authorization patterns
- **Data Sanitization**: All outputs are sanitized for safe consumption
- **Rate Limiting**: Can be added at the server level if needed

## Troubleshooting

### Common Issues

**"Tool not found" errors:**

- Ensure all tool files are loaded in `bin/mcp_server`
- Check that FastMcp gem is properly installed
- Verify tool class names match registration

**Database connection errors:**

- Ensure Rails environment is properly loaded
- Check database configuration in `config/database.yml`
- Verify Rails server is running if needed

**Empty or incorrect responses:**

- Check that seed data exists: `bundle exec rails db:seed`
- Verify user IDs exist in the database
- Check Rails logs for detailed error messages

**Claude Desktop not connecting:**

- Verify MCP server path in Claude configuration
- Check that `bin/mcp_server` is executable
- Ensure no firewall blocking STDIO communication

### Debug Mode

Add debug logging to tools:

```ruby
def call(params)
  Rails.logger.info "MCP Tool called with: #{params.inspect}"
  # ... rest of implementation
end
```

Monitor Rails logs while using MCP tools to see detailed execution information.

## Future Enhancements

- **Resource Support**: Add MCP resources for sharing data with AI models
- **Prompt Templates**: Create reusable prompt templates for common interactions
- **Real-time Updates**: Implement SSE transport for live updates
- **Authentication**: Add token-based auth for secure remote access
- **Analytics**: Track tool usage and effectiveness
- **Custom Tools**: Framework for users to create their own analysis tools

## References

- [Fast-MCP Documentation](https://github.com/yjacquin/fast-mcp)
- [Model Context Protocol Specification](https://modelcontextprotocol.io/)
- [Claude Desktop MCP Setup](https://claude.ai/docs/mcp)
- [Growth Atlas API Documentation](./api.md)
