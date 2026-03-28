---
name: learn
description: >
  Quick end-of-session learning capture. Runs /self-improve to extract lessons,
  then analyzes the improvements backlog to suggest which skill would benefit
  most from optimization. Use at the end of every Claude Code session, or when
  you say "learn", "what did we learn", "capture learnings", "end of session",
  "session wrap up", or "daily improve".
---

# Learn

End-of-session learning capture and optimization recommendation.
Run this before ending any Claude Code session.

## Step 1: Run Self-Improve

Invoke `/self-improve` to scan the current conversation and extract lessons.
Wait for it to complete fully (including any routing and file writes).

## Step 2: Session Stats

After `/self-improve` completes, briefly summarize:
- How many lessons were captured this session
- Where they were routed (CLAUDE.md, memory, skills, improvements)
- Any new skills that were created

## Step 3: Optimization Recommendation

Analyze the current state to recommend the next skill to optimize:

1. **Check the backlog** — Read `.turbo/improvements.md` if it exists. Count mentions per skill.
2. **Check optimization history** — Read `.turbo/optimize-log/` if it exists. Note which skills have been optimized recently and their current scores.
3. **Check recent lessons** — Look at what `/self-improve` just captured. Are there correction patterns pointing at a specific skill?
4. **Check skill freshness** — List skills in `~/.claude/skills/`. Identify any that:
   - Have never been optimized (no entry in optimize-log)
   - Were last optimized more than 2 weeks ago
   - Have been modified by `/self-improve` multiple times without a full optimization pass

5. **Rank and recommend** — Pick the top candidate and explain why:

```
📊 Session captured: 3 lessons (1 → CLAUDE.md, 1 → memory, 1 → code-review skill)

💡 Optimization suggestion: /code-review
   Reason: 4 improvement notes in backlog, 2 corrections this session,
   last optimized 3 weeks ago. Run `/nightly-optimize code-review` to improve it.
```

If no strong candidate exists, say so:
```
📊 Session captured: 1 lesson (1 → CLAUDE.md)

✅ All skills look healthy. No optimization needed right now.
```

## Step 4: Remind About Nightly Runs

If a skill was recommended and the user hasn't run `/nightly-optimize` in the
past week (check optimize-log timestamps), add a gentle nudge:

```
🌙 Tip: Run `/nightly-optimize` before bed to let Claude improve
   this skill automatically while you sleep.
```

## Notes

- This skill is intentionally lightweight — it's meant to be a 30-second
  habit at the end of each session, not a deep analysis.
- The real work happens in `/self-improve` (lesson extraction) and
  `/nightly-optimize` (skill optimization). This skill just connects them.
- If context is running low (<15%), skip Step 3 and just run `/self-improve`.
  Optimization analysis can wait for the next session.
