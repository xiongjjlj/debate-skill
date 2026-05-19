# debate-skill

> Adversarial Builder–Critic debate loop for Claude Code. Iterates on a research piece / pitch / product proposal until a critic agent passes or max rounds hit.

`/debate` is a Claude Code **slash command** (not a `~/.claude/skills/` skill). It orchestrates two specialist subagents:

- **debate-builder** — produces the strongest version of the artifact, responds to critic challenges concretely (no hand-waving).
- **debate-critic** — adversarial reviewer covering 4 lenses (PE / industry / numerical / visual) and emits structured findings (fatal / severe / improvement / gap).

---

## What this is for

Use `/debate` when you have a draft (research report, investment thesis, product proposal, pitch deck outline, etc.) and want a structured stress test instead of a generic "review this" pass.

In real use on a 6-万字 PE 行业研究报告:

| Round | Issues found | Fully resolved | Resolved rate |
|---|---|---|---|
| R1 | 14 (4 fatal + 10 severe) | 12 + 2 partial | 86% |
| R2 | 11 (3 fatal + 8 severe) | 7 + 4 partial | 64% |
| R3 | 5 (2 fatal + 3 severe) | 5 inline | n/a |
| **3 rounds total** | **30** | **~24** | **~80%** |

Typical fatals it catches: TAM arithmetic mismatches, attribution errors (quote from podcast guest credited to host), CAGR units (annual-new vs cumulative-installed), PSR currency mixing.

---

## Install

### Quick (one-liner)

```bash
curl -fsSL https://raw.githubusercontent.com/xiongjjlj/debate-skill/main/install.sh | bash
```

### Manual

```bash
git clone https://github.com/xiongjjlj/debate-skill.git
cd debate-skill
./install.sh             # or  ./install.sh --force  to overwrite
```

This drops 3 files into your Claude Code config:

```
~/.claude/commands/debate.md
~/.claude/agents/debate-builder.md
~/.claude/agents/debate-critic.md
```

Restart Claude Code (or open a new session) for the command to register.

---

## Usage

```
/debate <topic in any language> [--max-rounds N] [--depth quick|deep]
```

Examples:

```
/debate 我想做一份具身智能 2026 的 PE 研究报告

/debate Review this pitch deck for a B2B SaaS Series A — /path/to/deck.pdf  --max-rounds 3

/debate 给我一个对 stablecoin 行业未来 5 年的判断  --depth deep
```

**Flags**:
- `--max-rounds N` — cap iterations. Default 6. For most cases 3 is enough; resolved-rate decays after R3.
- `--depth quick` — builder keeps it lighter; `--depth deep` — go deeper. Default lets builder decide.
- If your topic contains file paths or URLs, they're passed to the builder verbatim.

---

## Pass criteria

The orchestrator stops when **0 fatal + 0 severe** remain, OR when max-rounds hits.

Tuning hint: on PE research workloads, the empirically right setting is `max-rounds 3` + accept partial resolution on R3 — going further has diminishing returns, and R3-found issues are usually fresh-eye catches that R1/R2 missed rather than the critic finding new defects to push back on.

---

## How it differs from "just asking Claude to review"

| Plain review | `/debate` |
|---|---|
| One pass, qualitative | Multi-round loop with explicit stop criterion |
| Generic checklist | 4-lens critic (PE / industry / numerical / visual) — never generic |
| Author may dodge | Builder must respond concretely to each issue, file path & line if applicable |
| Process narrative bleeds into final | Final artifact is clean; round-N artifacts are internal ERRATA only |

---

## Updating

```bash
cd <where you cloned debate-skill>
git pull
./install.sh --force
```

---

## Related

- [industry-report-skill](https://github.com/xiongjjlj/industry-report-skill) — PE-grade industry report generator. `/debate` is its mandatory Phase 5 reviewer.
