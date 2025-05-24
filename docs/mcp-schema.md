# Growth Atlas - MCP Schema

## Overview

This document outlines the Machine-Callable Protocol (MCP) schema for the Growth Atlas application. The schema defines the structure of data objects and their relationships, ensuring consistent interaction between the API, clients, and AI integrations.

## Core Schema Definitions

### User

```json
{
  "user": {
    "id": "string (uuid)",
    "name": "string",
    "email": "string",
    "role": "string (enum: admin, member, guest)",
    "created_at": "datetime",
    "updated_at": "datetime"
  }
}
```

### GrowthEvent

```json
{
  "growth_event": {
    "id": "string (uuid)",
    "user_id": "string (uuid)",
    "title": "string",
    "description": "string",
    "date": "datetime",
    "privacy_level": "string (enum: public, private, group)",
    "tags": ["string"],
    "created_at": "datetime",
    "updated_at": "datetime"
  }
}
```

### KnowledgeNode

```json
{
  "knowledge_node": {
    "id": "string (uuid)",
    "title": "string",
    "description": "string",
    "owner_id": "string (uuid)",
    "tags": ["string"],
    "connected_node_ids": ["string (uuid)"],
    "created_at": "datetime",
    "updated_at": "datetime"
  }
}
```

### UserSkill

```json
{
  "user_skill": {
    "id": "string (uuid)",
    "user_id": "string (uuid)",
    "knowledge_node_id": "string (uuid)",
    "level": "integer (1-5)",
    "spike_rating": "float (0.0-1.0)",
    "created_at": "datetime",
    "updated_at": "datetime"
  }
}
```

### Tag

```json
{
  "tag": {
    "id": "string (uuid)",
    "name": "string",
    "created_at": "datetime",
    "updated_at": "datetime"
  }
}
```

## GraphQL Schema

### Types

```graphql
type User {
  id: ID!
  name: String!
  email: String!
  role: UserRole!
  growthEvents: [GrowthEvent!]
  userSkills: [UserSkill!]
  createdAt: DateTime!
  updatedAt: DateTime!
}

enum UserRole {
  ADMIN
  MEMBER
  GUEST
}

type GrowthEvent {
  id: ID!
  user: User!
  title: String!
  description: String
  date: DateTime!
  privacyLevel: PrivacyLevel!
  tags: [Tag!]
  createdAt: DateTime!
  updatedAt: DateTime!
}

enum PrivacyLevel {
  PUBLIC
  PRIVATE
  GROUP
}

type KnowledgeNode {
  id: ID!
  title: String!
  description: String
  owner: User!
  tags: [Tag!]
  connectedNodes: [KnowledgeNode!]
  userSkills: [UserSkill!]
  createdAt: DateTime!
  updatedAt: DateTime!
}

type UserSkill {
  id: ID!
  user: User!
  knowledgeNode: KnowledgeNode!
  level: Int!
  spikeRating: Float!
  createdAt: DateTime!
  updatedAt: DateTime!
}

type Tag {
  id: ID!
  name: String!
  growthEvents: [GrowthEvent!]
  knowledgeNodes: [KnowledgeNode!]
  createdAt: DateTime!
  updatedAt: DateTime!
}
```

### Queries

```graphql
type Query {
  user(id: ID!): User
  currentUser: User
  growthEvent(id: ID!): GrowthEvent
  growthEvents(
    userId: ID
    tagIds: [ID!]
    privacyLevel: PrivacyLevel
    from: DateTime
    to: DateTime
    limit: Int
    offset: Int
  ): [GrowthEvent!]
  knowledgeNode(id: ID!): KnowledgeNode
  knowledgeNodes(
    ownerId: ID
    tagIds: [ID!]
    connectedToNodeId: ID
    limit: Int
    offset: Int
  ): [KnowledgeNode!]
  userSkill(userId: ID!, knowledgeNodeId: ID!): UserSkill
  userSkills(
    userId: ID
    knowledgeNodeId: ID
    minLevel: Int
    maxLevel: Int
    limit: Int
    offset: Int
  ): [UserSkill!]
  tags(search: String, limit: Int, offset: Int): [Tag!]
  recommendLearningOpportunities(userId: ID!): [KnowledgeNode!]
  recommendTeachingOpportunities(userId: ID!): [KnowledgeNode!]
}
```

### Mutations

```graphql
type Mutation {
  createUser(input: CreateUserInput!): CreateUserPayload
  updateUser(input: UpdateUserInput!): UpdateUserPayload
  createGrowthEvent(input: CreateGrowthEventInput!): CreateGrowthEventPayload
  updateGrowthEvent(input: UpdateGrowthEventInput!): UpdateGrowthEventPayload
  deleteGrowthEvent(input: DeleteGrowthEventInput!): DeleteGrowthEventPayload
  createKnowledgeNode(
    input: CreateKnowledgeNodeInput!
  ): CreateKnowledgeNodePayload
  updateKnowledgeNode(
    input: UpdateKnowledgeNodeInput!
  ): UpdateKnowledgeNodePayload
  deleteKnowledgeNode(
    input: DeleteKnowledgeNodeInput!
  ): DeleteKnowledgeNodePayload
  connectKnowledgeNodes(
    input: ConnectKnowledgeNodesInput!
  ): ConnectKnowledgeNodesPayload
  disconnectKnowledgeNodes(
    input: DisconnectKnowledgeNodesInput!
  ): DisconnectKnowledgeNodesPayload
  createUserSkill(input: CreateUserSkillInput!): CreateUserSkillPayload
  updateUserSkill(input: UpdateUserSkillInput!): UpdateUserSkillPayload
  deleteUserSkill(input: DeleteUserSkillInput!): DeleteUserSkillPayload
  createTag(input: CreateTagInput!): CreateTagPayload
  updateTag(input: UpdateTagInput!): UpdateTagPayload
  deleteTag(input: DeleteTagInput!): DeleteTagPayload
}
```

## Versioning Strategy

1. **Semantic Versioning**

   - Follow SemVer (Major.Minor.Patch)
   - Major version changes for breaking changes
   - Minor version changes for backward-compatible additions
   - Patch version changes for backward-compatible fixes

2. **Deprecation Policy**

   - Fields and endpoints are marked as deprecated before removal
   - Deprecated features remain for at least one major version cycle
   - Documentation is updated to reflect deprecation status

3. **Schema Evolution**
   - Add new fields and types instead of modifying existing ones
   - Use union types for extensibility
   - Provide clear migration paths for clients
