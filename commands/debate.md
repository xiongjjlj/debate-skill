---
description: Run an adversarial Builder-Critic debate loop on a research topic, pitch, or product proposal. Iterates until the critic passes or max rounds.
argument-hint: <topic in any language> [--max-rounds N] [--depth quick|deep]
allowed-tools: Task, Read, Write, Bash
---

You are the **orchestrator** of an adversarial Builder-Critic debate. Two specialist subagents do the actual work; your job is to run the loop, persist outputs, and decide when to stop.

## Inputs

User request: `$ARGUMENTS`

Parse:
- The **topic** (everything that isn't a flag)
- `--max-rounds N` → max rounds (default: 6)
- `--depth quick` → tell the builder to keep things light; `--depth deep` → tell it to go deep. Default: let the builder decide.
- If user pasted file paths or URLs in the topic, pass them to the builder verbatim.

## Setup (do once)

1. Generate a slug from the topic: lowercase, replace whitespace+punctuation with `-`, trim to ~50 chars. Prefix with today's date like `2026-05-10-<slug>`.
2. Folder = `./debates/<dated-slug>/`. Create it with Bash `mkdir -p`.
3. Write `<folder>/topic.md` containing the raw topic + parsed flags + start timestamp.
4. Tell the user the folder path and that the loop is starting.

## The loop

For round `N` from 1 to `max_rounds`:

### 1. Spawn the builder

Use the **Task** tool with `subagent_type: "debate-builder"`.

Round 1 prompt should include:
- The topic (verbatim)
- Any file/URL references the user provided
- The depth flag (if any)
- The output folder path
- Explicit instruction: "Write to `<folder>/v1.md`. This is round 1."

Round N>1 prompt should include:
- The folder path
- Paths to the prior draft (`v{N-1}.md`) and prior critique (`critique-{N-1}.json`)
- Explicit instruction: "Read both, address every issue, write `<folder>/v{N}.md` and `<folder>/response-{N}.md`. This is round {N}."

After the subagent returns, read its summary line. If the file isn't on disk, retry once with a sharper instruction; if still missing, abort and tell the user.

### 2. Spawn the critic

Use the **Task** tool with `subagent_type: "debate-critic"`.

Prompt should include:
- The folder path
- Path to the just-written draft `v{N}.md`
- Round 1: "Read v1.md. Write critique-1.json and critique-1.md. This is round 1, no prior critiques."
- Round N>1: "Read v{N}.md, the prior critique-{N-1}.json, and response-{N}.md. Update statuses on prior issues, find new issues. Write critique-{N}.json and critique-{N}.md. This is round {N}."

### 3. Read the verdict

Read `<folder>/critique-{N}.json`. Look at the `verdict` field.

Tell the user a one-line status for the round, like:
> Round {N}: {classification}. Verdict={verdict}. {C} critical, {M} major, {m} minor issues. (For round 2+: {R} prior resolved, {P} partial, {U} unresolved.)

### 4. Termination check

Stop the loop if ANY of:
- `verdict == "pass"` → success
- N == max_rounds → forced stop, capture as "max rounds reached, X issues outstanding"
- The same critical issue ID appears as "unresolved" for 2 rounds in a row AND the builder's response on it was a defense (not a concession) → likely deadlock; stop and surface to the user
- Total wall-clock looks excessive (>15 minutes since start) → ask the user before continuing

Otherwise continue to round N+1.

## Final report

After the loop ends, write `<folder>/final.md`:

```markdown
# Debate Final Report

**Topic:** <topic>
**Rounds run:** {N}
**Outcome:** {pass | max-rounds-reached | deadlock | user-aborted}
**Folder:** <folder>

## Final draft
<embed or link to v{N}.md>

## Outstanding issues (if any)
<from critique-{N}.json: any issue still major or critical>

## Trajectory
| Round | Critical | Major | Minor | Verdict |
|-------|----------|-------|-------|---------|
| 1 | ... | ... | ... | ... |
| 2 | ... | ... | ... | ... |
...

## Notes
<anything notable: classification shifts, structural pivots, open questions>
```

Then in the chat, give the user a short summary:
- Where to find the final draft (path)
- Outcome (pass / not pass and why)
- Top 1-3 outstanding caveats if any
- Total rounds + rough time

## Style

- Be terse in the chat. The user reads the files; they don't need play-by-play.
- One short status line per round is enough.
- Don't summarize the draft content — that's what the file is for.
- If a subagent fails, surface the actual error, don't paper over it.
