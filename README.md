# Growth Atlas

An AI-powered platform for tracking skill development, knowledge connections, and facilitating collaborative learning through personalized recommendations and mentorship matching.

## Features

### Core Functionality

- **User Profiles**: Comprehensive skill tracking with levels (1-5) and spike ratings
- **Growth Events**: Track learning milestones and achievements
- **Knowledge Graph**: Connect related skills and concepts
- **Recommendations**: AI-powered suggestions for learning, mentorship, and teaching opportunities
- **GraphQL API**: Modern, type-safe API with comprehensive query and mutation support

### AI Integration

- **Roast Workflows**: Structured AI workflows for analysis and recommendations
- **MCP Integration**: Model Context Protocol tools for AI assistants (Claude Desktop)
- **Smart Analysis**: User skill analysis, knowledge graph insights, and personalized learning paths
- **Mentorship Matching**: Intelligent pairing of learners with mentors

## Technology Stack

- **Backend**: Rails 8.0.2 (API-only mode)
- **Database**: PostgreSQL with comprehensive schema
- **API**: GraphQL with graphql-ruby
- **Type Safety**: Sorbet with strict typing
- **Testing**: RSpec with comprehensive test coverage
- **AI Integration**: Roast workflows + MCP tools
- **Authentication**: JWT-based (ready for implementation)

## Quick Start

### Prerequisites

- Ruby 3.3.0+
- PostgreSQL 12+
- Node.js 18+ (for pnpm)

### Installation

```bash
# Clone the repository
git clone https://github.com/your-username/growth-atlas.git
cd growth-atlas

# Install dependencies
bundle install
pnpm install

# Setup database
bundle exec rails db:create
bundle exec rails db:migrate
bundle exec rails db:seed

# Run tests
bundle exec rspec

# Start the server
bundle exec rails server
```

### MCP Integration (AI Assistant Support)

Growth Atlas includes Model Context Protocol support for AI assistants like Claude Desktop:

```bash
# Start the MCP server
./bin/mcp_server
```

Add to your Claude Desktop configuration (`~/.config/claude_desktop_config.json` or `~/Library/Application Support/Claude/claude_desktop_config.json`):

```json
{
  "mcpServers": {
    "growth-atlas": {
      "command": "/path/to/growth-atlas/bin/mcp_server"
    }
  }
}
```

#### Example AI Interactions

- "Analyze user 7's skills and recommend learning opportunities"
- "Show me the knowledge graph overview and health status"
- "Create a learning path for improving Ruby skills"
- "Find mentorship opportunities for data science beginners"

## API Usage

### GraphQL Endpoint

```
POST /graphql
```

### Example Queries

**Get User with Skills:**

```graphql
query GetUser($id: ID!) {
  user(id: $id) {
    id
    name
    email
    userSkills {
      level
      spikeRating
      knowledgeNode {
        title
        description
      }
    }
  }
}
```

**Create Growth Event:**

```graphql
mutation CreateGrowthEvent($input: CreateGrowthEventInput!) {
  createGrowthEvent(input: $input) {
    success
    growthEvent {
      id
      title
      date
      description
    }
    errors {
      message
    }
  }
}
```

**Get Recommendations:**

```graphql
query GetRecommendations($userId: ID!) {
  recommendations(userId: $userId) {
    type
    title
    description
    confidenceScore
    reasoning
  }
}
```

## Development

### Architecture

- **Models**: Core domain models with ActiveRecord
- **Services**: Business logic in dedicated service objects
- **GraphQL**: Types, queries, mutations, and resolvers
- **AI Tools**: Roast workflows and MCP tools for AI integration

### Guidelines

- All code must pass Sorbet type checking (`bundle exec srb tc`)
- Comprehensive test coverage required (unit + integration)
- Follow GraphQL best practices for API design
- Use Roast workflows for all AI-powered features

### Testing

```bash
# Run all tests
bundle exec rspec

# Run specific test suites
bundle exec rspec spec/models/
bundle exec rspec spec/graphql/
bundle exec rspec spec/mcp/

# Test MCP tools directly
ruby test_mcp.rb

# Type check
bundle exec srb tc
```

### Roast Workflows

```bash
# List available workflows
bundle exec roast list

# Run specific workflow
bundle exec roast run .roast/workflows/user_analysis/skill_analysis.yml
```

## Project Status

### ✅ Completed Phases

1. **Project Setup & Dependencies** - Rails 8.0.2, GraphQL, Sorbet, testing framework
2. **Core Domain Models** - User, GrowthEvent, KnowledgeNode, UserSkill, Tags
3. **GraphQL API** - Complete type system, queries, mutations, and resolvers
4. **Roast AI Integration** - Workflows, tools, and MCP server implementation

### 🚧 Current Phase: Production Readiness

Next priorities:

- Authentication & authorization implementation
- Caching and performance optimization
- Deployment configuration (Docker, CI/CD)
- API rate limiting and security hardening
- Real-time features (WebSockets/SSE)

### 🔮 Future Enhancements

- Real-time collaboration features
- Advanced analytics and insights
- Mobile app integration
- Enterprise features (teams, organizations)
- Advanced AI features (learning path optimization, content generation)

## Documentation

- [API Documentation](docs/api.md)
- [MCP Integration Guide](docs/mcp-integration.md)
- [Development Phases](docs/phases.md)
- [GraphQL Patterns](docs/graphql-patterns.md)
- [Roast Workflows](docs/roast-workflow.md)

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
