---
name: question-template
description: Use this skill when you need to ask users multiple-choice questions. Provides structured format for creating clear, organized questions with numbered options.
---

# Question Template Skill

## Purpose

Use this skill when you need to ask the user structured questions with multiple-choice options. This format is particularly useful for:

- Gathering user preferences before implementation
- Clarifying ambiguous requirements
- Offering multiple valid approaches for a task
- Collecting configuration choices

## When to Use

Activate this skill when:
- You need to present 2-4 distinct options to the user
- The task requires user input to proceed
- Multiple valid approaches exist and user preference matters
- You're following the Task Execution Protocol's clarification phase

## Format Structure

### Basic Template

```
1. [Question content]?
   - (a) [Option A description]
   - (b) [Option B description]
   - (c) [Option C description]
   - (other) [Custom input prompt]

2. [Question content]?
   - (a) [Option A description]
   - (b) [Option B description]
   - (other) [Custom input prompt]
```

### Guidelines

1. **Question Numbering**
   - Use sequential numbers (1, 2, 3...)
   - Each question should be clear and specific
   - End with a question mark

2. **Option Format**
   - Use lowercase letters in parentheses: (a), (b), (c)
   - Each option should be mutually exclusive
   - Provide 2-4 predefined options per question
   - Always include (other) as the last option for custom input

3. **Option Descriptions**
   - Keep descriptions concise but informative
   - Explain trade-offs or implications when relevant
   - Use parallel structure across options

4. **Custom Input (other)**
   - Always provide as the final option
   - Use prompts like:
     - "Custom input"
     - "Specify your own approach"
     - "Other (please describe)"

## Examples

### Example 1: Technical Choice

```
1. Which state management approach should we use?
   - (a) Redux - Full-featured state management with DevTools support
   - (b) Context API - Lightweight built-in React solution
   - (c) Zustand - Minimal boilerplate with hooks-based API
   - (other) Suggest your preferred library

2. Should we implement optimistic updates?
   - (a) Yes - Better UX but more complex error handling
   - (b) No - Simpler implementation, wait for server confirmation
   - (other) Custom approach
```

### Example 2: Implementation Scope

```
1. What level of validation should we implement?
   - (a) Client-side only - Fast feedback but not secure
   - (b) Server-side only - Secure but slower UX
   - (c) Both client and server - Best UX and security
   - (other) Specify custom validation strategy

2. Should we add unit tests now?
   - (a) Yes - Write tests alongside implementation
   - (b) No - Implement feature first, test later
   - (other) Partial testing (specify which parts)
```

### Example 3: Architecture Decision

```
1. How should we structure the API endpoints?
   - (a) RESTful - Standard resource-based routes
   - (b) GraphQL - Flexible query language
   - (c) RPC-style - Action-oriented endpoints
   - (other) Describe your preferred approach

2. Where should we deploy this service?
   - (a) AWS Lambda - Serverless, auto-scaling
   - (b) Docker container - Consistent environment
   - (c) Traditional server - Full control
   - (other) Suggest alternative
```

## Integration with AskUserQuestion Tool

When using the `AskUserQuestion` tool, adapt this format to the tool's parameter structure:

```typescript
{
  questions: [{
    question: "Which state management approach should we use?",
    header: "State Mgmt",
    multiSelect: false,
    options: [
      {
        label: "Redux",
        description: "Full-featured state management with DevTools support"
      },
      {
        label: "Context API",
        description: "Lightweight built-in React solution"
      },
      {
        label: "Zustand",
        description: "Minimal boilerplate with hooks-based API"
      }
    ]
  }]
}
```

Note: The `AskUserQuestion` tool automatically provides an "Other" option, so you don't need to include it explicitly in the options array.

## Best Practices

1. **Question Clarity**
   - Make questions specific and unambiguous
   - Focus on one decision per question
   - Avoid compound questions

2. **Option Quality**
   - Ensure options are truly distinct
   - Provide enough context for informed decision
   - Don't overwhelm with too many options (2-4 is ideal)

3. **Context Provision**
   - Give background information before presenting questions
   - Explain why the choice matters
   - Mention any constraints or requirements

4. **Progressive Refinement**
   - Start with high-level questions
   - Ask follow-up questions based on answers
   - Don't try to capture everything in one go

## Anti-Patterns to Avoid

❌ **Don't**: Present questions without context
```
1. Which one?
   - (a) Option A
   - (b) Option B
```

✅ **Do**: Provide clear context and descriptions
```
1. Which authentication method should we implement for the API?
   - (a) JWT tokens - Stateless, good for distributed systems
   - (b) Session cookies - Stateful, simpler to invalidate
```

---

❌ **Don't**: Mix different concerns in one question
```
1. Should we use TypeScript and add tests?
   - (a) Yes to both
   - (b) No to both
   - (c) Only TypeScript
   - (d) Only tests
```

✅ **Do**: Separate into distinct questions
```
1. Should we use TypeScript?
   - (a) Yes - Type safety and better IDE support
   - (b) No - Keep using JavaScript

2. Should we add tests?
   - (a) Yes - Write tests alongside implementation
   - (b) No - Implement feature first
```

---

❌ **Don't**: Use vague option descriptions
```
1. Which approach?
   - (a) First way
   - (b) Second way
   - (c) Third way
```

✅ **Do**: Explain implications clearly
```
1. Which caching strategy should we use?
   - (a) In-memory cache - Fast but lost on restart
   - (b) Redis - Persistent and distributed
   - (c) No caching - Simpler but slower
```

## Template Variations

### Binary Choice (Yes/No)

```
1. Should we implement feature X?
   - (a) Yes - [Benefits and implications]
   - (b) No - [Rationale for skipping]
   - (other) Modified approach
```

### Multiple Features Selection

```
1. Which optional features should we include?
   - (a) All features - [Full implementation]
   - (b) Core features only - [Minimal viable]
   - (c) Core + Feature X - [Specific combination]
   - (other) Custom feature set
```

### Prioritization Question

```
1. What should we prioritize?
   - (a) Performance - Optimize for speed
   - (b) Developer experience - Focus on clean code
   - (c) Feature completeness - Implement all requirements
   - (other) Different priority
```
