# Eval Criteria Templates

Use these as starting points when `/nightly-optimize` asks you to define
eval criteria for a skill. Copy the relevant section to
`.turbo/evals/<skill-name>.md` and customize for your project.

---

## Code Review Skill

1. Does the output identify at least one genuine issue in the code?
2. Is every finding actionable — does it say what to change and where?
3. Are there zero false positives (flagging correct code as wrong)?
4. Does the review respect the project's existing patterns and conventions?
5. Is the output concise (no filler paragraphs or generic advice)?

## Security Review Skill

1. Does the output check for the OWASP Top 10 categories relevant to the code?
2. Does every finding include the specific file and line (or region) affected?
3. Are there zero false alarms about standard library usage?
4. Does it flag at least one issue not caught by static analysis tools?
5. Does it distinguish severity levels (critical vs. informational)?

## Commit Message Skill

1. Is the subject line under 72 characters?
2. Does the subject use imperative mood ("Add" not "Added")?
3. Does the body explain WHY the change was made, not just WHAT?
4. Are breaking changes called out explicitly?

## Test Writing Skill

1. Does every generated test assert at least one meaningful behavior?
2. Do the tests follow the same patterns as existing tests in the project?
3. Are edge cases covered (null inputs, empty collections, boundary values)?
4. Can all generated tests run successfully against the current code?
5. Are test names descriptive enough to understand the scenario without reading the body?

## Documentation Skill

1. Does the output match the tone of existing project documentation?
2. Are all code examples syntactically valid and runnable?
3. Does it cover the "why" in addition to the "how"?
4. Are prerequisite steps included when relevant?

## PR Description Skill

1. Does the description summarize what changed and why in the first paragraph?
2. Are breaking changes or migration steps called out?
3. Is there a testing section describing how the changes were verified?
4. Is the description under 500 words (concise, not exhaustive)?

## Deployment / DevOps Skill

1. Does every step include rollback instructions?
2. Are environment-specific differences called out (dev vs staging vs prod)?
3. Does it verify success after each critical step?
4. Are secrets and credentials handled safely (not hardcoded, not logged)?

## .NET / C# Specific Skill

1. Does the output follow the project's existing namespace and folder conventions?
2. Are async/await patterns used correctly (no sync-over-async)?
3. Does it use dependency injection consistent with the project's DI container?
4. Are nullable reference types handled properly?
5. Does generated code compile without warnings?

## WoW Addon Skill (Lua)

1. Does the output use correct WoW API function names for the target expansion?
2. Are event registrations cleaned up properly (UnregisterEvent on unload)?
3. Does it respect the private aura / restricted API boundaries?
4. Are saved variables structured correctly for the TOC metadata?
5. Does the Lua code follow the project's existing style (local vs global, naming)?
