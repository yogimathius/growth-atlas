# Growth Atlas - GraphQL API Documentation

## Overview

This document provides comprehensive documentation for all GraphQL queries and mutations available in the Growth Atlas API. All examples include query variables and can be copy-pasted directly into any GraphQL client.

**Note**: GraphiQL playground setup is pending due to gem loading issues. For now, you can test the API using:

- **curl** commands as shown in examples below
- **Postman** or **Insomnia** GraphQL clients
- **Apollo Studio** sandbox
- The frontend GraphQL Code Generator will create full TypeScript types

## API Endpoint

- **GraphQL Endpoint**: `http://localhost:3001/graphql`
- **Method**: POST
- **Content-Type**: application/json

## Authentication

Most operations require authentication. Include the JWT token in the `Authorization` header:

```
Authorization: Bearer <your_jwt_token>
```

## Testing Examples

### Basic Schema Introspection

```bash
curl -H "Content-Type: application/json" -X POST -d '{"query":"{ __schema { queryType { name } } }"}' http://localhost:3001/graphql
```

### Get All Tags

```bash
curl -H "Content-Type: application/json" -X POST -d '{"query":"{ tags { id name } }"}' http://localhost:3001/graphql
```

## Queries

### 1. Get Current User

**Description**: Retrieve the currently authenticated user's information.

**Query**:

```graphql
query GetCurrentUser {
  currentUser {
    id
    name
    email
    role
    createdAt
    updatedAt
  }
}
```

**Variables**: None

**curl Example**:

```bash
curl -H "Content-Type: application/json" -H "Authorization: Bearer <your_token>" -X POST -d '{"query":"query GetCurrentUser { currentUser { id name email role createdAt updatedAt } }"}' http://localhost:3001/graphql
```

---

### 2. Get User by ID

**Description**: Retrieve a specific user by their ID.

**Query**:

```graphql
query GetUser($id: ID!) {
  user(id: $id) {
    id
    name
    email
    role
    createdAt
    updatedAt
    growthEvents {
      id
      title
      description
      date
      privacyLevel
    }
    userSkills {
      id
      level
      spikeRating
      knowledgeNode {
        id
        title
        description
      }
    }
  }
}
```

**Variables**:

```json
{
  "id": "1"
}
```

**curl Example**:

```bash
curl -H "Content-Type: application/json" -X POST -d '{"query":"query GetUser($id: ID!) { user(id: $id) { id name email role } }", "variables": {"id": "1"}}' http://localhost:3001/graphql
```

---

### 3. Get Growth Events

**Description**: Retrieve growth events with optional filtering.

**Query**:

```graphql
query GetGrowthEvents(
  $userId: ID
  $tagIds: [ID!]
  $privacyLevel: PrivacyLevel
  $from: String
  $to: String
  $limit: Int
  $offset: Int
) {
  growthEvents(
    userId: $userId
    tagIds: $tagIds
    privacyLevel: $privacyLevel
    from: $from
    to: $to
    limit: $limit
    offset: $offset
  ) {
    id
    title
    description
    date
    privacyLevel
    createdAt
    updatedAt
    user {
      id
      name
      email
    }
    tags {
      id
      name
    }
  }
}
```

**Variables**:

```json
{
  "userId": "1",
  "privacyLevel": "PUBLIC",
  "limit": 10,
  "offset": 0
}
```

---

### 4. Get Single Growth Event

**Description**: Retrieve a specific growth event by ID.

**Query**:

```graphql
query GetGrowthEvent($id: ID!) {
  growthEvent(id: $id) {
    id
    title
    description
    date
    privacyLevel
    createdAt
    updatedAt
    user {
      id
      name
      email
    }
    tags {
      id
      name
    }
  }
}
```

**Variables**:

```json
{
  "id": "1"
}
```

---

### 5. Get Knowledge Nodes

**Description**: Retrieve knowledge nodes with optional filtering.

**Query**:

```graphql
query GetKnowledgeNodes(
  $ownerId: ID
  $tagIds: [ID!]
  $connectedToNodeId: ID
  $limit: Int
  $offset: Int
) {
  knowledgeNodes(
    ownerId: $ownerId
    tagIds: $tagIds
    connectedToNodeId: $connectedToNodeId
    limit: $limit
    offset: $offset
  ) {
    id
    title
    description
    createdAt
    updatedAt
    owner {
      id
      name
      email
    }
    tags {
      id
      name
    }
    connectedNodes {
      id
      title
      description
    }
    userSkills {
      id
      level
      spikeRating
      user {
        id
        name
      }
    }
  }
}
```

**Variables**:

```json
{
  "ownerId": "1",
  "limit": 20,
  "offset": 0
}
```

---

### 6. Get Single Knowledge Node

**Description**: Retrieve a specific knowledge node by ID.

**Query**:

```graphql
query GetKnowledgeNode($id: ID!) {
  knowledgeNode(id: $id) {
    id
    title
    description
    createdAt
    updatedAt
    owner {
      id
      name
      email
    }
    tags {
      id
      name
    }
    connectedNodes {
      id
      title
      description
      owner {
        id
        name
      }
    }
    userSkills {
      id
      level
      spikeRating
      user {
        id
        name
        email
      }
    }
  }
}
```

**Variables**:

```json
{
  "id": "1"
}
```

---

### 7. Get User Skills

**Description**: Retrieve user skills with optional filtering.

**Query**:

```graphql
query GetUserSkills(
  $userId: ID
  $knowledgeNodeId: ID
  $minLevel: Int
  $maxLevel: Int
  $limit: Int
  $offset: Int
) {
  userSkills(
    userId: $userId
    knowledgeNodeId: $knowledgeNodeId
    minLevel: $minLevel
    maxLevel: $maxLevel
    limit: $limit
    offset: $offset
  ) {
    id
    level
    spikeRating
    createdAt
    updatedAt
    user {
      id
      name
      email
    }
    knowledgeNode {
      id
      title
      description
      tags {
        id
        name
      }
    }
  }
}
```

**Variables**:

```json
{
  "userId": "1",
  "minLevel": 3,
  "limit": 10
}
```

---

### 8. Get Single User Skill

**Description**: Retrieve a specific user skill by user and knowledge node IDs.

**Query**:

```graphql
query GetUserSkill($userId: ID!, $knowledgeNodeId: ID!) {
  userSkill(userId: $userId, knowledgeNodeId: $knowledgeNodeId) {
    id
    level
    spikeRating
    createdAt
    updatedAt
    user {
      id
      name
      email
    }
    knowledgeNode {
      id
      title
      description
      tags {
        id
        name
      }
    }
  }
}
```

**Variables**:

```json
{
  "userId": "1",
  "knowledgeNodeId": "1"
}
```

---

### 9. Get Tags

**Description**: Retrieve all available tags.

**Query**:

```graphql
query GetTags {
  tags {
    id
    name
    createdAt
    updatedAt
    growthEvents {
      id
      title
    }
    knowledgeNodes {
      id
      title
    }
  }
}
```

**Variables**: None

**curl Example**:

```bash
curl -H "Content-Type: application/json" -X POST -d '{"query":"{ tags { id name } }"}' http://localhost:3001/graphql
```

---

### 10. Get Learning Recommendations

**Description**: Get AI-powered learning recommendations for a user.

**Query**:

```graphql
query GetLearningRecommendations($userId: ID!) {
  recommendLearningOpportunities(userId: $userId) {
    id
    title
    description
    tags {
      id
      name
    }
    userSkills {
      id
      level
      spikeRating
      user {
        id
        name
      }
    }
  }
}
```

**Variables**:

```json
{
  "userId": "1"
}
```

---

### 11. Get Teaching Recommendations

**Description**: Get AI-powered teaching opportunities for a user.

**Query**:

```graphql
query GetTeachingRecommendations($userId: ID!) {
  recommendTeachingOpportunities(userId: $userId) {
    id
    title
    description
    tags {
      id
      name
    }
    userSkills {
      id
      level
      spikeRating
      user {
        id
        name
      }
    }
  }
}
```

**Variables**:

```json
{
  "userId": "1"
}
```

---

## Mutations

### 1. Create User

**Description**: Create a new user account.

**Mutation**:

```graphql
mutation CreateUser($input: CreateUserInput!) {
  createUser(input: $input) {
    user {
      id
      name
      email
      role
      createdAt
      updatedAt
    }
    errors
  }
}
```

**Variables**:

```json
{
  "input": {
    "name": "John Doe",
    "email": "john.doe@example.com",
    "password": "securepassword123",
    "role": "MEMBER"
  }
}
```

---

### 2. Update User

**Description**: Update an existing user's information.

**Mutation**:

```graphql
mutation UpdateUser($input: UpdateUserInput!) {
  updateUser(input: $input) {
    user {
      id
      name
      email
      role
      updatedAt
    }
    errors
  }
}
```

**Variables**:

```json
{
  "input": {
    "id": "1",
    "name": "John Smith",
    "email": "john.smith@example.com"
  }
}
```

---

### 3. Create Growth Event

**Description**: Create a new growth event.

**Mutation**:

```graphql
mutation CreateGrowthEvent($input: CreateGrowthEventInput!) {
  createGrowthEvent(input: $input) {
    growthEvent {
      id
      title
      description
      date
      privacyLevel
      createdAt
      user {
        id
        name
      }
      tags {
        id
        name
      }
    }
    errors
  }
}
```

**Variables**:

```json
{
  "input": {
    "title": "Completed Ruby on Rails Course",
    "description": "Successfully finished the comprehensive Ruby on Rails course with hands-on projects",
    "date": "2024-01-15T10:00:00Z",
    "privacyLevel": "PUBLIC",
    "tagIds": ["1", "2"]
  }
}
```

---

### 4. Update Growth Event

**Description**: Update an existing growth event.

**Mutation**:

```graphql
mutation UpdateGrowthEvent($input: UpdateGrowthEventInput!) {
  updateGrowthEvent(input: $input) {
    growthEvent {
      id
      title
      description
      date
      privacyLevel
      updatedAt
      tags {
        id
        name
      }
    }
    errors
  }
}
```

**Variables**:

```json
{
  "input": {
    "id": "1",
    "title": "Completed Advanced Ruby on Rails Course",
    "description": "Successfully finished the comprehensive Ruby on Rails course with advanced topics and hands-on projects",
    "privacyLevel": "PRIVATE"
  }
}
```

---

### 5. Delete Growth Event

**Description**: Delete a growth event.

**Mutation**:

```graphql
mutation DeleteGrowthEvent($input: DeleteGrowthEventInput!) {
  deleteGrowthEvent(input: $input) {
    success
    errors
  }
}
```

**Variables**:

```json
{
  "input": {
    "id": "1"
  }
}
```

---

### 6. Create Knowledge Node

**Description**: Create a new knowledge node.

**Mutation**:

```graphql
mutation CreateKnowledgeNode($input: CreateKnowledgeNodeInput!) {
  createKnowledgeNode(input: $input) {
    knowledgeNode {
      id
      title
      description
      createdAt
      owner {
        id
        name
      }
      tags {
        id
        name
      }
    }
    errors
  }
}
```

**Variables**:

```json
{
  "input": {
    "title": "React Hooks",
    "description": "Modern React development using hooks for state management and side effects",
    "tagIds": ["3", "4"]
  }
}
```

---

### 7. Update Knowledge Node

**Description**: Update an existing knowledge node.

**Mutation**:

```graphql
mutation UpdateKnowledgeNode($input: UpdateKnowledgeNodeInput!) {
  updateKnowledgeNode(input: $input) {
    knowledgeNode {
      id
      title
      description
      updatedAt
      tags {
        id
        name
      }
    }
    errors
  }
}
```

**Variables**:

```json
{
  "input": {
    "id": "1",
    "title": "Advanced React Hooks",
    "description": "Advanced React development using custom hooks, context, and performance optimization techniques"
  }
}
```

---

### 8. Delete Knowledge Node

**Description**: Delete a knowledge node.

**Mutation**:

```graphql
mutation DeleteKnowledgeNode($input: DeleteKnowledgeNodeInput!) {
  deleteKnowledgeNode(input: $input) {
    success
    errors
  }
}
```

**Variables**:

```json
{
  "input": {
    "id": "1"
  }
}
```

---

### 9. Connect Knowledge Nodes

**Description**: Create a connection between two knowledge nodes.

**Mutation**:

```graphql
mutation ConnectKnowledgeNodes($input: ConnectKnowledgeNodesInput!) {
  connectKnowledgeNodes(input: $input) {
    knowledgeNodeConnection {
      id
      knowledgeNode {
        id
        title
      }
      connectedNode {
        id
        title
      }
      createdAt
    }
    errors
  }
}
```

**Variables**:

```json
{
  "input": {
    "knowledgeNodeId": "1",
    "connectedNodeId": "2"
  }
}
```

---

### 10. Disconnect Knowledge Nodes

**Description**: Remove a connection between two knowledge nodes.

**Mutation**:

```graphql
mutation DisconnectKnowledgeNodes($input: DisconnectKnowledgeNodesInput!) {
  disconnectKnowledgeNodes(input: $input) {
    success
    errors
  }
}
```

**Variables**:

```json
{
  "input": {
    "knowledgeNodeId": "1",
    "connectedNodeId": "2"
  }
}
```

---

### 11. Create User Skill

**Description**: Create a new user skill.

**Mutation**:

```graphql
mutation CreateUserSkill($input: CreateUserSkillInput!) {
  createUserSkill(input: $input) {
    userSkill {
      id
      level
      spikeRating
      createdAt
      user {
        id
        name
      }
      knowledgeNode {
        id
        title
      }
    }
    errors
  }
}
```

**Variables**:

```json
{
  "input": {
    "knowledgeNodeId": "1",
    "level": 4,
    "spikeRating": 0.8
  }
}
```

---

### 12. Update User Skill

**Description**: Update an existing user skill.

**Mutation**:

```graphql
mutation UpdateUserSkill($input: UpdateUserSkillInput!) {
  updateUserSkill(input: $input) {
    userSkill {
      id
      level
      spikeRating
      updatedAt
      user {
        id
        name
      }
      knowledgeNode {
        id
        title
      }
    }
    errors
  }
}
```

**Variables**:

```json
{
  "input": {
    "id": "1",
    "level": 5,
    "spikeRating": 0.9
  }
}
```

---

### 13. Delete User Skill

**Description**: Delete a user skill.

**Mutation**:

```graphql
mutation DeleteUserSkill($input: DeleteUserSkillInput!) {
  deleteUserSkill(input: $input) {
    success
    errors
  }
}
```

**Variables**:

```json
{
  "input": {
    "id": "1"
  }
}
```

---

### 14. Create Tag

**Description**: Create a new tag.

**Mutation**:

```graphql
mutation CreateTag($input: CreateTagInput!) {
  createTag(input: $input) {
    tag {
      id
      name
      createdAt
    }
    errors
  }
}
```

**Variables**:

```json
{
  "input": {
    "name": "Machine Learning"
  }
}
```

---

### 15. Update Tag

**Description**: Update an existing tag.

**Mutation**:

```graphql
mutation UpdateTag($input: UpdateTagInput!) {
  updateTag(input: $input) {
    tag {
      id
      name
      updatedAt
    }
    errors
  }
}
```

**Variables**:

```json
{
  "input": {
    "id": "1",
    "name": "Deep Learning"
  }
}
```

---

### 16. Delete Tag

**Description**: Delete a tag.

**Mutation**:

```graphql
mutation DeleteTag($input: DeleteTagInput!) {
  deleteTag(input: $input) {
    success
    errors
  }
}
```

**Variables**:

```json
{
  "input": {
    "id": "1"
  }
}
```

---

## Authentication Mutations

### 1. Login

**Description**: Authenticate a user and receive a JWT token.

**Mutation**:

```graphql
mutation Login($input: LoginInput!) {
  login(input: $input) {
    token
    user {
      id
      name
      email
      role
    }
    errors
  }
}
```

**Variables**:

```json
{
  "input": {
    "email": "john.doe@example.com",
    "password": "securepassword123"
  }
}
```

---

### 2. Register

**Description**: Register a new user account.

**Mutation**:

```graphql
mutation Register($input: RegisterInput!) {
  register(input: $input) {
    token
    user {
      id
      name
      email
      role
    }
    errors
  }
}
```

**Variables**:

```json
{
  "input": {
    "name": "Jane Smith",
    "email": "jane.smith@example.com",
    "password": "securepassword123",
    "role": "MEMBER"
  }
}
```

---

## Enums

### PrivacyLevel

- `PUBLIC` - Visible to everyone
- `PRIVATE` - Visible only to the owner
- `GROUP` - Visible to group members

### UserRole

- `ADMIN` - Full access to all features
- `MEMBER` - Standard user access
- `GUEST` - Limited read-only access

## Scalars

### DateTime

- ISO 8601 formatted date string (e.g., "2024-01-15T10:00:00Z")

### ID

- String identifier for resources

## Error Handling

All mutations return an `errors` field that contains an array of error messages if the operation fails:

```json
{
  "errors": ["Email has already been taken", "Password is too short"]
}
```

## Testing Tools

### curl Examples

Test basic connectivity:

```bash
curl -H "Content-Type: application/json" -X POST -d '{"query":"{ __schema { queryType { name } } }"}' http://localhost:3001/graphql
```

Get available tags:

```bash
curl -H "Content-Type: application/json" -X POST -d '{"query":"{ tags { id name } }"}' http://localhost:3001/graphql
```

### Recommended GraphQL Clients

1. **Postman** - Full-featured with GraphQL support
2. **Insomnia** - Simple and clean GraphQL interface
3. **Apollo Studio** - Official Apollo GraphQL playground
4. **Altair GraphQL Client** - Electron-based standalone client

**Note**: GraphiQL web interface setup is pending. The above clients provide excellent alternatives for API testing and exploration.
