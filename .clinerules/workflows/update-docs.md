# Update Documentation Workflow

This workflow helps keep all documentation in sync with code changes.

## Usage
```
/update-docs.md
```

Or for specific docs:
```
/update-docs.md memory-bank
/update-docs.md api
/update-docs.md readme
```

## Steps

### 1. Review Recent Changes
I will check what's changed recently:

```bash
git log --oneline -10
git diff --stat HEAD~5..HEAD
```

### 2. Identify Documentation Needs
I will determine which docs need updating:

<search_files>
  <path>.</path>
  <regex>TODO|FIXME|DEPRECATED</regex>
  <file_pattern>*.dart</file_pattern>
</search_files>

### 3. Update Memory Bank
I will update Memory Bank files:

**activeContext.md**:
- Current work focus
- Recent decisions
- Next steps

**progress.md**:
- Completed features
- Updated milestones
- Test status

**troubleshooting.md**:
- New issues resolved
- Solutions documented

### 4. Update Feature Documentation
If feature docs exist:

<read_file>
  <path>memory-bank/features/</path>
</read_file>

I will update relevant feature documentation.

### 5. Update API Documentation
For backend changes:

```bash
cd services/api
# Generate OpenAPI spec
python -m src.main --openapi > docs/api/openapi.yaml
```

### 6. Update README
I will check if README needs updates:

<read_file>
  <path>README.md</path>
</read_file>

Updates might include:
- New features
- Changed setup steps
- Updated dependencies

### 7. Update CHANGELOG
I will add entries to CHANGELOG.md:

```markdown
## [Unreleased]
### Added
- [New features]

### Changed
- [Modified features]

### Fixed
- [Bug fixes]
```

### 8. Create ADRs (if needed)
For architectural decisions:

<ask_followup_question>
  <question>Were any significant architectural decisions made?
  
If yes, I'll create an ADR in memory-bank/adr/</question>
  <options>["Yes, create ADR", "No, skip"]</options>
</ask_followup_question>

### 9. Verify Documentation Quality
I will check for:
- ✅ Broken links
- ✅ Outdated version numbers
- ✅ Missing sections
- ✅ Code examples accuracy

### 10. Summary
I will provide a summary of documentation updates:

```
Documentation Updates
====================

Updated Files:
- memory-bank/activeContext.md
- memory-bank/progress.md
- [other files]

Created:
- [new docs]

Recommendations:
- [suggestions]
```

---

**Best Practice**: Update docs immediately after implementing features, not later.
