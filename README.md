# Claude Self-Improve

A one-command setup for self-improving Claude Code workflows. Installs [Turbo](https://github.com/tobihagemann/turbo) skills for session-level learning and adds a custom `/nightly-optimize` skill that uses the [AutoResearch](https://github.com/karpathy/autoresearch) pattern to automatically improve your skills overnight.

## What You Get

### Layer 1: Session Learning (via Turbo)
- `/self-improve` — After each session, extracts lessons from corrections, repeated guidance, failure modes, and preferences. Routes them to CLAUDE.md, auto memory, or skills.
- `/finalize` — Full QA pipeline (test → simplify → review → self-improve → commit → PR)
- 40+ other composable dev skills

### Layer 2: Skill Optimization (custom)
- `/nightly-optimize` — Picks a skill, runs it through an automated improve → test → score → keep/discard loop. Uses the AutoResearch methodology to make skills measurably better over time.

### Layer 3: Daily Habit
- `/learn` — A quick alias that runs `/self-improve` with a prompt to also check the improvements backlog and suggest which skill to optimize next.

## Quick Start

```bash
# Clone this repo
git clone https://github.com/YOUR_USERNAME/claude-self-improve.git ~/.claude-self-improve

# Run the installer
chmod +x ~/.claude-self-improve/install.sh
~/.claude-self-improve/install.sh
```

The installer will:
1. Clone Turbo to `~/.turbo/repo/`
2. Copy all Turbo skills to `~/.claude/skills/`
3. Install the custom skills (`nightly-optimize`, `learn`)
4. Create `~/.turbo/config.json`
5. Add `.turbo/` to your global gitignore
6. Generate the `permissions.allow` entries you need
7. Optionally add the context-tracking status line

After install, open Claude Code and run:
```
/learn
```

## Usage

### End of Every Session
```
/learn
```
Runs self-improvement, captures lessons, and tells you what skill would benefit most from overnight optimization.

### Nightly / Weekly Optimization
```
/nightly-optimize
```
Interactively picks a skill to optimize, asks you for eval criteria (or uses defaults), and runs the improvement loop. Use with `--yes` flag for fully autonomous overnight runs.

### Full QA Pipeline
```
/finalize
```
Turbo's full post-implementation pipeline including self-improvement.

## File Structure

```
~/.claude-self-improve/        # This repo
├── install.sh                 # One-command installer
├── skills/
│   ├── nightly-optimize/
│   │   └── SKILL.md           # AutoResearch-style skill optimizer
│   └── learn/
│       └── SKILL.md           # Quick daily self-improve + suggestions
├── templates/
│   └── eval-criteria.md       # Example eval criteria for common skill types
└── README.md
```

## Requirements

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) (Max 5x or higher recommended for orchestrator workflows)
- Git
- [GitHub CLI](https://cli.github.com/) (recommended, used by Turbo's PR skills)

## How the Improvement Loop Works

```
Daily Work → /learn (captures lessons) → lessons route to CLAUDE.md / memory / skills
                                              ↓
                              /nightly-optimize (picks weakest skill)
                                              ↓
                              modify SKILL.md → test outputs → score → keep/discard
                                              ↓
                                         repeat N times
                                              ↓
                              improved skill → next day's work is better → repeat
```

## Customization

### Eval Criteria
The `/nightly-optimize` skill works best when you define eval criteria per skill. Store them in your project's `.turbo/evals/` directory:

```markdown
<!-- .turbo/evals/code-review.md -->
1. Does the output identify at least one genuine issue?
2. Is every finding actionable (not vague)?
3. Are there zero false positives?
4. Does it respect the project's existing patterns?
```

If no eval file exists for a skill, `/nightly-optimize` will generate default criteria based on the skill's description and ask you to confirm before proceeding.

### Iteration Count
Default is 10 iterations. Override with:
```
/nightly-optimize iterations=25
```

## License

MIT
