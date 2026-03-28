---
name: nightly-optimize
description: >
  Automatically improve a Claude Code skill using the AutoResearch methodology.
  Runs an iterative loop: generate test outputs → score against eval criteria →
  modify the SKILL.md → re-test → keep if better, discard if not → repeat.
  Use when you want to "optimize a skill", "improve a skill overnight",
  "run autoresearch on a skill", "make a skill better", "nightly optimize",
  or "skill improvement loop".
---

# Nightly Optimize

Iteratively improve a Claude Code skill by running it against eval criteria and
modifying the SKILL.md to increase the pass rate. Based on the
[AutoResearch](https://github.com/karpathy/autoresearch) methodology.

## Arguments

- `$ARGUMENTS` — Optional: skill name to optimize. If omitted, auto-select from the improvements backlog.
- `iterations=N` — Number of optimization iterations (default: 10).

## Step 1: Select Target Skill

### If a skill name was provided:
1. Locate the skill at `~/.claude/skills/$ARGUMENTS/SKILL.md`
2. Read the SKILL.md fully
3. Proceed to Step 2

### If no skill name was provided (auto-select):
1. Check if `.turbo/improvements.md` exists — scan it for patterns (which skills get mentioned most, which have the most noted issues)
2. List all skills in `~/.claude/skills/` and read their descriptions (first 5 lines of each SKILL.md)
3. Check git log for recent `/self-improve` commits that modified skills — identify which skills are getting the most churn
4. Check auto memory at `~/.claude/projects/*/memory/` for mentions of skill frustrations or repeated corrections
5. Rank skills by: (a) frequency of noted improvements, (b) recent correction churn, (c) frequency of use in recent sessions
6. Present the top 3 candidates with rationale and ask the user to pick one using `AskUserQuestion`:
   - Skill A — [reason]
   - Skill B — [reason]
   - Skill C — [reason]

## Step 2: Load or Create Eval Criteria

1. Check for an existing eval file at `.turbo/evals/<skill-name>.md`
2. If it exists, read it and present the criteria to the user for confirmation
3. If it does NOT exist:
   a. Read the full SKILL.md
   b. Analyze what the skill does, what inputs it takes, what outputs it produces
   c. Generate 4-6 binary (yes/no) eval criteria that define what a GOOD output looks like
   d. Present them to the user for approval using `AskUserQuestion`:
      - **Approve** — use these criteria
      - **Edit** — let me modify them first
   e. Save approved criteria to `.turbo/evals/<skill-name>.md`

### Eval Criteria Rules
- Every criterion MUST be binary: yes or no, pass or fail
- Criteria must be specific enough to be checkable but not so narrow the model games them
- Include at least one criterion about output quality/usefulness
- Include at least one criterion about avoiding common failure modes for this skill type
- Do NOT include subjective criteria like "is it good" — be concrete

## Step 3: Create Baseline

1. Create a git branch: `optimize/<skill-name>-<date>`
2. Copy the current SKILL.md as the baseline: `cp SKILL.md SKILL.md.baseline`
3. Generate 5 representative test inputs for this skill
   - If the skill operates on code, use real files from the current project
   - If the skill operates on text/prompts, create diverse sample inputs
   - If the skill is a workflow, simulate the workflow trigger conditions
4. Run the skill against all 5 test inputs and collect outputs
5. Score each output against all eval criteria (pass/fail per criterion per output)
6. Compute baseline score: `(total passes) / (total criteria × total inputs) × 100`
7. Record baseline in `.turbo/optimize-log/<skill-name>.md`:

```markdown
# Optimization Log: <skill-name>
Started: <timestamp>
Baseline score: <score>%

## Iteration 0 (baseline)
Score: <score>%
SKILL.md: unchanged
```

## Step 4: Optimization Loop

Repeat for N iterations (default 10):

### 4a: Analyze Failures
- Review which eval criteria failed and on which test inputs
- Identify patterns: what kinds of outputs are failing and why?
- Look at the SKILL.md instructions — what's missing, vague, or misleading?

### 4b: Modify SKILL.md
- Make ONE targeted change to the SKILL.md based on the failure analysis
- Changes should be:
  - Specific: address a concrete failure pattern
  - Minimal: change as little as possible to test one hypothesis
  - Reversible: easy to undo if it doesn't help
- Common improvement types:
  - Add a missing instruction or constraint
  - Clarify an ambiguous step
  - Add an example for an edge case
  - Reorder steps for better flow
  - Add a validation/check step
  - Remove an instruction that's causing confusion

### 4c: Test
- Run the modified skill against the SAME 5 test inputs
- Score each output against all eval criteria
- Compute new score

### 4d: Keep or Discard
- **If new score > previous best score:** KEEP the change
  - `git add` the modified SKILL.md
  - `git commit -m "optimize(<skill-name>): <what changed> — score <old>% → <new>%"`
  - Update the log
- **If new score <= previous best score:** DISCARD the change
  - `git checkout -- <path to SKILL.md>`
  - Log the failed attempt (what was tried, why it didn't help)
- **If new score == 100%:** STOP early — skill is passing all criteria

### 4e: Log
Append to `.turbo/optimize-log/<skill-name>.md`:

```markdown
## Iteration N
Change: <description of what was modified>
Score: <score>% (previous: <prev>%)
Result: KEPT / DISCARDED
Failures: <which criteria still fail on which inputs>
```

## Step 5: Report Results

After all iterations (or early stop):

1. Compute improvement: `final_score - baseline_score`
2. Summarize changes that were kept (from git log on the branch)
3. Present results:

```
Optimization complete: <skill-name>
Baseline:  <baseline>%
Final:     <final>%
Change:    +<delta>% over <N> iterations (<kept> kept, <discarded> discarded)

Changes applied:
1. <change 1 summary>
2. <change 2 summary>
...
```

4. Ask user using `AskUserQuestion`:
   - **Merge** — merge the optimization branch into the current branch
   - **Review** — show the full diff before deciding
   - **Discard** — delete the branch and revert to baseline

5. If merged, check if the skill is a Turbo skill (has matching directory in `~/.turbo/repo/skills/`):
   - If yes, ask if the user wants to run `/contribute-turbo` to submit improvements upstream

## Step 6: Update Improvements Backlog

If `.turbo/improvements.md` had entries related to this skill, mark them as addressed
with today's date and the optimization results.

## Writing Guidelines

- When modifying SKILL.md files, match the existing tone and format exactly
- Use imperative mood for instructions
- Keep changes minimal and targeted — one hypothesis per iteration
- Never remove working instructions — only add, clarify, or reorder
- If a change breaks something that was working, always discard it
- Prefer adding constraints over removing flexibility
