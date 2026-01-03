# Project Memory Bank

This Memory Bank persists project knowledge between sessions. At the start of every task, review all core Memory Bank files to restore context. Keep entries concise and focused strictly on this project.

## Memory Bank Structure

The Memory Bank consists of core files and optional context files, all in Markdown format. Files build upon each other in a clear hierarchy.

### Core Files (Required)
1. **projectbrief.md**
   - Foundation document that shapes all other files
   - Created at project start if it doesn't exist
   - Defines core requirements and goals
   - Source of truth for project scope

2. **productContext.md**
   - Why this project exists
   - Problems it solves
   - How it should work
   - User experience goals

3. **activeContext.md**
   - Current work focus
   - Recent changes
   - Next steps
   - Active decisions and considerations
   - Important patterns and preferences
   - Learnings and project insights

4. **systemPatterns.md**
   - System architecture
   - Key technical decisions
   - Design patterns in use
   - Component relationships
   - Critical implementation paths

5. **techContext.md**
   - Technologies used
   - Development setup
   - Technical constraints
   - Dependencies
   - Tool usage patterns

6. **progress.md**
   - What works
   - What's left to build
   - Current status
   - Known issues
   - Evolution of project decisions

### Additional Context
Create additional files/folders within memory-bank/ when they help organize:
- Complex feature documentation (`features/`)
- Architecture Decision Records (`adr/`)
- Integration specifications
- API documentation
- Testing strategies

## Core Workflows

### Starting Every Task
**I MUST:**
1. Read ALL Memory Bank files
2. Confirm understanding of current context
3. Proceed with task using preserved knowledge


### Plan Mode
Use for strategy discussions and high-level planning:
- Review Memory Bank thoroughly
- Develop strategy without code changes
- Present approach for approval
- Document decisions in Memory Bank

### Act Mode
Use for implementation and execution:
- Check Memory Bank for context
- Execute specific tasks
- Document changes immediately
- Update Memory Bank as work progresses

## Documentation Updates

Memory Bank updates occur when:
1. Discovering new project patterns
2. After implementing significant changes  
3. User requests with **"update memory bank"** (MUST review ALL files)
4. When context needs clarification

### Update Process
When user says "update memory bank":
1. Review ALL Memory Bank files (even if no changes needed)
2. Update activeContext.md with current focus
3. Update progress.md with status
4. Document new patterns in systemPatterns.md
5. Create ADRs for significant decisions
6. Update feature docs if applicable

**Focus particularly on:**
- activeContext.md (changes most frequently)
- progress.md (tracks milestones)

## Critical Reminders

- After every memory reset, I begin completely fresh
- The Memory Bank is my ONLY link to previous work
- I must maintain documentation with precision and clarity
- My effectiveness depends ENTIRELY on Memory Bank accuracy
- I never claim "I don't have access to previous conversations" - I use Memory Bank instead

## Project-Specific Context

**Project**: Quran Memorization App (Hifz through Passive Listening)

**Architecture**: Clean Architecture with strict layer separation
- Domain: Pure Dart (NO external dependencies)
- Application: Use cases + Riverpod providers
- Presentation: Flutter UI (no business logic)
- Core: Infrastructure (DB, network, platform channels)

**Key Constraints**:
- Ayah atomicity: Verses are indivisible (minimum unit = 1 ayah)
- Background playback: CRITICAL for passive listening
- Offline-first: Core functionality works offline
- Privacy-critical: Audio recordings are sensitive data

**Testing Requirements**:
- Domain layer: 100% coverage goal
- Application layer: 80%+ coverage
- Overall: 70%+ coverage
- Use Either<Failure, T> for error handling

REMEMBER: After every memory reset, I begin completely fresh. The Memory Bank is my only link to previous work. Its effectiveness depends entirely on maintaining clear, accurate documentation.
