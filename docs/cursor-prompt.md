# Growth Atlas - Ready-to-Use Cursor Prompt

Use the following prompt when working with Cursor to ensure consistent development following the project's guidelines:

```
Map out the Growth Atlas project according to the documented requirements and phased plan.

Follow these key principles:
1. Test-Driven Development: Write a failing test before any implementation
2. Type Safety: All code must be fully typed with Sorbet
3. Atomic Commits: Make one logical change per commit
4. GraphQL API: Design the API for flexibility and client-driven queries
5. AI Integration: Use Roast for all AI workflows
6. Documentation: Keep docs updated as you build

For the current phase, implement the following:
[DESCRIBE CURRENT TASK HERE]

Use Rails API-only architecture with GraphQL, Sorbet, and Roast. Prepare extensibility for any client, but don't scaffold a frontend yet.

Each commit must be atomic, type-checked, and tested. No dead code or skipped steps.
```

## Example Use Cases

### Phase 1: Setting Up Core Models

```
Map out the Growth Atlas project according to the documented requirements and phased plan.

Follow these key principles:
1. Test-Driven Development: Write a failing test before any implementation
2. Type Safety: All code must be fully typed with Sorbet
3. Atomic Commits: Make one logical change per commit
4. GraphQL API: Design the API for flexibility and client-driven queries
5. AI Integration: Use Roast for all AI workflows
6. Documentation: Keep docs updated as you build

For the current phase, implement the User model with:
- Fields: name, email, role (enum)
- Validations: presence of name and email, uniqueness of email
- Sorbet type annotations
- RSpec tests with FactoryBot
- Database migrations

Use Rails API-only architecture with GraphQL, Sorbet, and Roast. Prepare extensibility for any client, but don't scaffold a frontend yet.

Each commit must be atomic, type-checked, and tested. No dead code or skipped steps.
```

### Phase 2: Implementing GraphQL Queries

```
Map out the Growth Atlas project according to the documented requirements and phased plan.

Follow these key principles:
1. Test-Driven Development: Write a failing test before any implementation
2. Type Safety: All code must be fully typed with Sorbet
3. Atomic Commits: Make one logical change per commit
4. GraphQL API: Design the API for flexibility and client-driven queries
5. AI Integration: Use Roast for all AI workflows
6. Documentation: Keep docs updated as you build

For the current phase, implement the GraphQL query for retrieving a user's growth events with:
- Filtering by date range, privacy level, and tags
- Pagination support
- Authorization controls
- GraphQL type definitions
- RSpec tests for the query
- Roast workflow to validate query behavior

Use Rails API-only architecture with GraphQL, Sorbet, and Roast. Prepare extensibility for any client, but don't scaffold a frontend yet.

Each commit must be atomic, type-checked, and tested. No dead code or skipped steps.
```

### Phase 3: AI Integration

```
Map out the Growth Atlas project according to the documented requirements and phased plan.

Follow these key principles:
1. Test-Driven Development: Write a failing test before any implementation
2. Type Safety: All code must be fully typed with Sorbet
3. Atomic Commits: Make one logical change per commit
4. GraphQL API: Design the API for flexibility and client-driven queries
5. AI Integration: Use Roast for all AI workflows
6. Documentation: Keep docs updated as you build

For the current phase, implement a Roast workflow for suggesting learning opportunities with:
- Analysis of a user's existing skills
- Identification of knowledge graph gaps
- Generation of personalized learning recommendations
- Integration with the recommendation service
- RSpec tests for the recommendation service
- Roast workflow test cases

Use Rails API-only architecture with GraphQL, Sorbet, and Roast. Prepare extensibility for any client, but don't scaffold a frontend yet.

Each commit must be atomic, type-checked, and tested. No dead code or skipped steps.
```

## Tips for Effective Cursor Interaction

1. Be specific about the current task within the phase
2. Reference existing project documentation for details
3. Specify any dependencies or constraints
4. Clarify expected outputs (tests, migrations, models, etc.)
5. Remind Cursor to follow the project's coding guidelines
6. Focus on one aspect of a feature at a time
