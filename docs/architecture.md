# Growth Atlas - Architecture

## Overview

Growth Atlas is built as a Rails API-only application with GraphQL as the primary interface. This architecture provides flexibility for frontend integration while maintaining strong type safety and testing capabilities.

## Key Architectural Decisions

### 1. Rails API-only

Growth Atlas uses Rails in API-only mode for several reasons:

- Clean separation between backend and frontend concerns
- Optimized for API performance without view-related overhead
- Simplified deployment and scaling
- Flexibility to integrate with any frontend technology

### 2. GraphQL

GraphQL provides a flexible, type-safe API layer with the following benefits:

- Client-driven queries that minimize over-fetching and under-fetching
- Strong typing and schema validation
- Self-documenting API
- Efficient batch loading through dataloader pattern
- Excellent support for frontend tooling (Apollo, Relay, etc.)

### 3. Sorbet & Tapioca

Type safety is a core principle of Growth Atlas, implemented using:

- Sorbet for static type checking
- Tapioca for generating type definitions
- Type-safe interfaces throughout the codebase
- Compiler-like validation during development

### 4. Roast for AI Integration

Roast provides structured AI workflows that enable:

- Deterministic, testable AI integrations
- Clear separation between AI and business logic
- Consistent behavior across development environments
- Optimized test suite performance

## Application Layers

```
┌─────────────────────────────────────┐
│           GraphQL API Layer         │
│  (Types, Queries, Mutations, Subs)  │
├─────────────────────────────────────┤
│           Business Logic            │
│     (Services, Domain Models)       │
├───────────────┬─────────────────────┤
│  Data Layer   │    AI Integration   │
│   (Models)    │  (Roast Workflows)  │
└───────────────┴─────────────────────┘
```

### GraphQL API Layer

- **Types**: GraphQL object types that map to domain models
- **Queries**: Read operations with filtering, pagination, and authorization
- **Mutations**: Write operations with validation and error handling
- **Subscriptions**: Real-time updates (future phase)

### Business Logic

- **Services**: Encapsulated business logic and workflows
- **Domain Models**: Rich domain models with validations and business rules
- **Authorization**: Policy-based authorization controls
- **Validators**: Custom validation logic beyond simple model validations

### Data Layer

- **ActiveRecord Models**: Database-backed models with associations and validations
- **Type Definitions**: Sorbet type definitions for all models
- **Query Objects**: Encapsulated, optimized database queries
- **Seeds**: Realistic seed data for development and testing

### AI Integration

- **Roast Workflows**: Structured AI workflows for analysis and suggestions
- **Custom Tools**: Domain-specific tools for AI integrations
- **Recommendation Engine**: AI-powered recommendation system for learning opportunities
- **Analytics**: AI-enhanced analytics for personal and collective progress

## Directory Structure

```
app/
  ├── controllers/
  │   └── graphql_controller.rb
  ├── graphql/
  │   ├── types/
  │   ├── queries/
  │   ├── mutations/
  │   └── resolvers/
  ├── models/
  │   ├── user.rb
  │   ├── growth_event.rb
  │   ├── knowledge_node.rb
  │   ├── user_skill.rb
  │   └── tag.rb
  ├── services/
  │   ├── growth/
  │   ├── knowledge/
  │   └── recommendations/
  ├── policies/
  │   ├── growth_event_policy.rb
  │   └── knowledge_node_policy.rb
  └── workers/
      ├── analysis_worker.rb
      └── recommendation_worker.rb
config/
  └── graphql/
      └── schema.graphql
.roast/
  ├── initializers/
  └── workflows/
docs/
  ├── requirements.md
  ├── roadmap.md
  ├── phases.md
  ├── mcp-schema.md
  ├── roast-setup.md
  └── architecture.md
spec/
  ├── models/
  ├── graphql/
  ├── services/
  └── roast/
```

## Data Flow

1. **Client Request**: GraphQL query/mutation is received by GraphQL controller
2. **Authentication**: JWT-based authentication validates the user
3. **Authorization**: Policy-based authorization checks access rights
4. **Resolution**: GraphQL resolver processes the request
5. **Business Logic**: Services handle complex business logic
6. **Data Access**: Models and query objects retrieve/update data
7. **Response**: GraphQL formats and returns the response

## External Integrations

### Authentication

- JWT-based authentication
- OAuth providers (future phase)
- Role-based access control

### Background Processing

- Sidekiq for background jobs
- Scheduled analytics and recommendations
- Event-based processing

### Data Storage

- PostgreSQL for relational data
- Redis for caching and Sidekiq
- S3 for file storage (future phase)

## Frontend Integration

While Growth Atlas is backend-focused, it's designed for seamless integration with various frontend technologies:

- **GraphQL Clients**: Apollo Client, Relay, urql
- **Web Frameworks**: React, Vue, Angular, Remix, Next.js
- **Mobile**: React Native, Flutter (future phase)

## Deployment Architecture

```
┌─────────────┐      ┌─────────────┐
│   Client    │──────│    CDN      │
│ Application │      │             │
└─────────────┘      └─────────────┘
       │                    │
       ▼                    ▼
┌─────────────┐      ┌─────────────┐
│   API       │◄─────│  GraphQL    │
│ Gateway     │      │  Server     │
└─────────────┘      └─────────────┘
                            │
                            ▼
                     ┌─────────────┐
                     │ Background  │
                     │  Workers    │
                     └─────────────┘
                            │
                            ▼
┌─────────────┐      ┌─────────────┐
│   Redis     │◄─────│ PostgreSQL  │
│             │      │  Database   │
└─────────────┘      └─────────────┘
```

- **GraphQL Server**: Rails API application serving GraphQL
- **Background Workers**: Sidekiq workers for async processing
- **PostgreSQL**: Primary data store
- **Redis**: Caching and job queue
- **API Gateway**: Optional for multi-service architecture (future phase)
- **CDN**: Static asset delivery (future phase)

## Testing Strategy

1. **Unit Tests**: Model and service behavior
2. **GraphQL Tests**: Query and mutation behavior
3. **Integration Tests**: End-to-end workflows
4. **AI Workflow Tests**: Roast-powered tests for AI features
5. **Contract Tests**: Ensure API contract adherence

## Security Considerations

- **Authentication**: JWT with proper expiration and refresh mechanisms
- **Authorization**: Fine-grained policy-based access controls
- **Data Protection**: Privacy controls for sensitive user data
- **Input Validation**: GraphQL schema validation plus custom validations
- **Rate Limiting**: Protect against abuse and DOS attacks
- **Logging & Monitoring**: Security event logging and monitoring
