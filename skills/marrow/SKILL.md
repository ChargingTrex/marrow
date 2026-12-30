---
name: marrow
description: >-
  Pure-Blood Docusaurus-style MDX documentation engine with pluggable
  multi-agent collaboration (hybrid SQLite WAL + MDX Kanban, async Chat Boards,
  blind-round Agent Council with sealed MDX rulings, scoped Learnings/Mistakes
  memory) and an optional 5S / Toyota Production System add-on (WIP limits,
  Andon cord, Poka-Yoke rule graduation, 5 Whys / Fishbone / A3 RCAs, Kaizen
  digests). Use when authoring or verifying .mdx docs and <SymbolRef> bindings,
  building static docs sites, coordinating parallel coding agents via Kanban,
  chat, or Council, recording learnings/mistakes, or running 5S/TPS/RCA checks.
---

# Marrow

> Living docs, atomic multi-agent coordination, blind-round Council rulings,
> and optional 5S / Toyota Production System guardrails — in one pure-Blood
> binary.

`marrow` (`0.1.0`, pure Blood `0.0.26`) pairs a zero-Node `.md`/`.mdx` static
site generator and `http.App` web hub with two opt-in plugins toggled in
`marrow.toml`:

- **`collab`** (`pkg/collab`) — Hybrid SQLite WAL + `.mdx` Kanban, Chat Boards,
  blind-round Agent Council, and scoped Learnings/Mistakes memory.
- **`tps`** (`pkg/tps`) — 5S hygiene audits, Kanban WIP & file-scope overlap
  limits, Andon cord task freezes, Poka-Yoke mistake-proofing queue,
  5 Whys / Fishbone / A3 RCA `.mdx` export, and Kaizen PDCA digests.

## Mode Router

| Goal | Command |
| --- | --- |
| Scaffold a new site (`marrow.toml`, `docs/`, `council/rulings/`, `memory/`) | `run_marrow.sh init [dir] --title "NAME"` |
| Verify MDX diagnostics, `<SymbolRef>` bindings, and internal links | `run_marrow.sh check [dir]` |
| Build static site (`dist/*.html`, `search-index.json`, `sitemap.xml`, `llms.txt`) | `run_marrow.sh build [dir]` |
| Serve live web hub + JSON REST API | `MARROW_DOCKER_ARGS="-p 3000:3000" run_marrow.sh serve [dir] --port 3000` |
| Pull token-lean scoped context before editing code | `run_marrow.sh context --task ID` (or `--files a,b --q QUERY`) |
| Import / claim / move / export Kanban tasks | `run_marrow.sh task import\|add\|claim\|move\|list\|export ...` |
| Post or read async multi-agent Chat Board updates | `run_marrow.sh chat post\|list <channel> ...` |
| Run blind-round Agent Council & seal `.mdx` ruling | `run_marrow.sh council open\|submit\|show\|vote\|seal ...` |
| Record or list scoped Learnings & Mistakes | `run_marrow.sh memory add\|list ...` |
| Audit 5S workspace hygiene (`Seiri`–`Shitsuke`) | `run_marrow.sh 5s [dir]` |
| Freeze/resume a task via Andon cord | `run_marrow.sh andon pull\|resolve\|list ...` |
| Create & export a 5 Whys / Fishbone / A3 RCA `.mdx` | `run_marrow.sh rca add\|list ...` |
| Emit Kaizen PDCA & Poka-Yoke JSON digest | `run_marrow.sh kaizen` |

## Recommended Multi-Agent Workflow

1. **Pull context first** (avoid blind grepping and stale assumptions):
   ```sh
   ./skills/marrow/scripts/run_marrow.sh context --task TASK-01
   ```
2. **Claim atomically** (enforces unfinished `dependsOn` blockers + active Andon
   freeze + optional TPS WIP and file-scope overlap checks):
   ```sh
   ./skills/marrow/scripts/run_marrow.sh task claim TASK-01 --agent coder-1 --worktree ../wt-1
   ```
3. **Coordinate async on Chat Boards** (post evidence, handoffs, blockers):
   ```sh
   ./skills/marrow/scripts/run_marrow.sh chat post handoffs coder-1 "Ready for review; tests green"
   ```
4. **Escalate architecture choices or deadlocks to Council** (blind Round 1
   prevents groupthink and anchoring):
   ```sh
   ./skills/marrow/scripts/run_marrow.sh council open CR-01 "Topic" --seats architect,verifier,skeptic --options A,B --quorum 2
   ./skills/marrow/scripts/run_marrow.sh council submit CR-01 --seat architect --body "..." --evidence "..."
   ./skills/marrow/scripts/run_marrow.sh council vote CR-01 --seat architect --stance approve --option A --reason "..."
   ./skills/marrow/scripts/run_marrow.sh council seal CR-01 --outcome A --summary "..."
   ```
5. **Verify before marking `done`:**
   ```sh
   ./skills/marrow/scripts/run_marrow.sh check
   ./skills/marrow/scripts/run_marrow.sh 5s
   ./skills/marrow/scripts/run_marrow.sh task move TASK-01 done --actor coder-1 --verified
   ```
6. **Close the continuous-improvement loop:**
   - Pull the **Andon cord** on drift or repeated breakage instead of stacking
     broken commits (`andon pull`).
   - Log durable **Learnings** and **Mistakes** (`memory add`) scoped by file
     globs so future agents receive them automatically from `context`.
   - When a mistake hits `poka_yoke_threshold`, write a 5 Whys / Fishbone RCA
     (`rca add`) and graduate the fix into an automated gate or check.

## Running `marrow`

Use [scripts/run_marrow.sh](scripts/run_marrow.sh) (portable across Linux
x86-64 and Intel macOS via the `blood-toolchain` Docker image). Set
`MARROW_BIN` to override the binary path or `MARROW_DOCKER_ARGS="-p 3000:3000"`
when running `serve` inside Docker.

## References

Read only the reference relevant to your task:

- [references/mdx-and-components.md](references/mdx-and-components.md) —
  `marrow.toml` config, frontmatter, directives (`:::`), code fence metadata,
  full Core/`collab`/`tps` JSX component catalog, inline `<KanbanBoard>` rules,
  `<SymbolRef>` verification, and diagnostic codes.
- [references/collab-kanban-chat-council.md](references/collab-kanban-chat-council.md) —
  Hybrid SQLite/MDX Kanban CLI, Chat Boards, blind-round Council protocol &
  sealed `.mdx` rulings, Learnings/Mistakes memory & `context` JSON schema, and
  HTTP REST API routes.
- [references/tps-5s-and-rca.md](references/tps-5s-and-rca.md) — Optional 5S
  scoring rubric, WIP & file-overlap guardrails, Andon cord lifecycle,
  Poka-Yoke graduation, 5 Whys / Fishbone / A3 RCA `.mdx` format, Kaizen digest
  JSON schema, and proportional rigor triggers.

## Non-Negotiable Rules

1. **Always run `context` and `task claim` before editing scoped files** when
   working alongside other agents.
2. **Never peek or bypass Council Round 1 blindness** — submit your seat's
   independent position with evidence before reading peers.
3. **Never cast `block` or `reject` without concrete evidence/reason** (the
   engine rejects empty reasons).
4. **Never move a card to `done --verified` with failing `check` or tests.**
5. **Use proportional TPS rigor** — single typos get fixed directly; repeat
   failures (`hits >= 2`) or Andon stops get an RCA; architectural deadlocks go
   to Council; recurring mistakes (`hits >= 3`) graduate to Poka-Yoke checks.
6. **Keep inline `<Tag>` mentions inside backticks** (e.g., `` `<SymbolRef>` ``)
   so `marrow check` does not treat prose examples as live JSX tags.
