# Marrow

**Pure-Blood (`v0.0.26`) Docusaurus-style `.mdx` documentation engine with pluggable multi-agent collaboration (Hybrid SQLite WAL + `.mdx` Kanban, Chat Boards, blind-round Agent Council, Learnings/Mistakes memory) and an optional 5S / Toyota Production System (TPS) add-on.**

![Blood v0.0.26](https://img.shields.io/badge/Blood-v0.0.26-dc1f3a)
![Zero Node.js](https://img.shields.io/badge/Node.js-none-2ecc71)
![Zero FFI](https://img.shields.io/badge/FFI-zero-2ecc71)
![Tests](https://img.shields.io/badge/tests-14%20passed-2ecc71)
![Release Binary](https://img.shields.io/badge/binary-6.6%20MiB-d1bc8c)
![License](https://img.shields.io/badge/license-MIT-blue)
[![BloodPkg](https://bloodpkg.org/badge/chargingtrex/marrow.svg)](https://bloodpkg.org/pkg/chargingtrex/marrow/)

> **Description:** Pure-Blood Docusaurus-style MDX docs engine with opt-in Kanban, Chat Boards, blind-round Agent Council, scoped agent memory, and 5S/Toyota Production System (Andon, Poka-Yoke, 5 Whys RCA, Kaizen) add-ons.

---

## Why Marrow?

Most documentation sites are built on heavy Node/Webpack/React toolchains that take seconds to minutes to build and know nothing about the coding agents working alongside your repo.

**Marrow** compiles into a single **`6.6 MiB`** native Blood binary with **zero Node.js, zero npm, and zero FFI**:

* **Pure docs core (`pkg/mdx`):** Author Docusaurus-style `.md` and `.mdx` docs with frontmatter, `:::` directives, `<Tabs>`, `<Steps>`, `<CardGrid>`, code fence metadata, build-time syntax highlighting, Mermaid blocks, and `<SymbolRef>` code-to-doc verification.
* **Opt-in Agent Collaboration (`pkg/collab`):** Give humans and parallel coding agents one shared workspace — hybrid **SQLite WAL + `.mdx`** Kanban, async **Chat Boards**, a blind-round **Agent Council** that seals immutable `.mdx` rulings with recorded dissent, and **Learnings & Mistakes** memory injected into agent context via file globs.
* **Opt-in 5S & Toyota Production System (`pkg/tps`):** Layer real automated quality and flow controls on top — **5S hygiene audits**, **WIP limits** with overlapping file-scope blocking, an **Andon cord** that freezes broken tasks, **Poka-Yoke** repeat-mistake graduation, **5 Whys / Fishbone / A3 RCAs**, and **Kaizen** PDCA digests.

---

## Modular Architecture

```text
marrow.toml
├── [core]      always on   → pkg/mdx, site builder, http.App hub, apps/marrow
├── "collab"    add-on #1   → pkg/collab  (SQLite WAL + .mdx Kanban, Chat, Council, Memory)
└── "tps"       add-on #2   → pkg/tps     (5S, WIP limits, Andon, Poka-Yoke, 5 Whys RCA, Kaizen)
```

Omit `"collab"`, `"tps"`, or both from `marrow.toml` to run Marrow as a lightweight, docs-only static site generator.

### Hybrid Source of Truth

| Concern | Authority | Why |
| --- | --- | --- |
| Live task claims, dependencies, column moves, Andon freezes, Council blind-phase gating, mistake hit counts | **SQLite WAL** (`.marrow/marrow.db`) | Atomic, conflict-free concurrent access for parallel agents |
| Documentation, inline/exported Kanban snapshots, sealed Council rulings, Learnings/Mistakes, RCAs | **`.mdx` files in Git** | Human-readable, PR-diffable, and published straight into static HTML |

---

## Package Layout

| Package | Namespace | Caps | Purpose |
| --- | --- | --- | --- |
| `pkg/mdx` | `marrow.mdx` | `[]` *(pure)* | YAML frontmatter, TOML parser, JSX/MDX AST & prop validator, `import`/`export`, `{frontMatter.*}`/`{site.*}` interpolation, `:::` directives, code fence meta + highlighting, `<SymbolRef>` verifier, `glob_match`, inline `<KanbanBoard>` extractor |
| `pkg/collab` | `marrow.collab` | `[.Clock, .Fs, .Stdio]` | SQLite WAL store + `.mdx` exporters for Kanban boards, Chat Boards, blind-round Agent Council rulings, and scoped Learnings/Mistakes memory |
| `pkg/tps` | `marrow.tps` | `[.Clock, .Fs, .Stdio]` | Optional 5S audit engine (`Seiri`–`Shitsuke`), WIP & file-scope overlap guard, Andon cord, Poka-Yoke queue, 5 Whys/Fishbone/A3 RCA `.mdx` exporter, and Kaizen digest |
| `apps/marrow` | `marrow.app` | host CLI + server | Static site builder (`dist/`), `<SymbolRef>` & link checker, `http.App` web UI & `/api/v1/*` JSON API, plugin-gated CLI |

Also included:
* [AGENTS.md](AGENTS.md) — Repo-level instructions, agent workflow loop, and Blood `v0.0.26` rules.
* [skills/marrow/SKILL.md](skills/marrow/SKILL.md) — Agent skill with portable runner [run_marrow.sh](skills/marrow/scripts/run_marrow.sh) and detailed [references/](skills/marrow/references) (also mirrored at `../.agents/skills/marrow/`).

---

## Quick Start

### 1. Build & Test (Blood `v0.0.26`)

```sh
../bin/blood check
../bin/blood test
(cd apps/marrow && ../../bin/blood build -o ../../out/marrow)
```

*(On Intel macOS, `../bin/blood` and `run_marrow.sh` automatically invoke the Linux x86-64 binary inside the `blood-toolchain` Docker container.)*

### 2. Scaffold, Check, Build & Serve a Docs Site

```sh
RUN=./skills/marrow/scripts/run_marrow.sh

$RUN init ./my-docs --title "My Project"
cd ./my-docs
../$RUN check
../$RUN build
MARROW_DOCKER_ARGS="-p 3000:3000" ../$RUN serve --port 3000
```

`marrow build` emits into `dist/`:
* `<slug>.html` — static HTML pages with sidebar, article body, and right-hand TOC
* `assets/marrow.css` & `assets/marrow.js` — dark/light theme toggle, interactive tabs, copy-code buttons
* `search-index.json` — lightweight client search index
* `sitemap.xml` — search-engine sitemap
* `llms.txt` — LLM/agent-friendly page directory

---

## Configuration (`marrow.toml`)

```toml
[site]
title = "Marrow Docs"
version = "0.1.0"
url = "http://127.0.0.1:3000"
docs_dir = "docs"
out_dir = "dist"
db_path = ".marrow/marrow.db"

[plugins]
# Remove "collab" or "tps" (or both) for a pure docs-only site.
enabled = ["collab", "tps"]

[plugins.tps]
wip_limit_per_agent = 2
wip_limit_in_progress = 6
poka_yoke_threshold = 3
five_s_min_score = 85
```

---

## Extended Markdown / `.mdx` Examples

### Admonitions, Tabs, Code Metadata & Verified `<SymbolRef>`

````mdx
---
title: "Glass Surface"
sidebar_position: 2
---

# {frontMatter.title} — {site.title}

:::tip[Code-Verified Docs]
Bind doc sections to real code symbols with `<SymbolRef>` so `marrow check`
catches renames, deletions, and parameter-count drift.
:::

<Tabs groupId="os">
  <TabItem value="mac" label="macOS" default>Run `marrow serve`</TabItem>
  <TabItem value="linux" label="Linux">Run `./out/marrow serve`</TabItem>
</Tabs>

```blood title="src/surface.blood" {2} showLineNumbers check
pub fn apply_tint(mut cfg: Config, amount: f32) -> u8 {
    return 0
}
```

<SymbolRef file="src/surface.blood" symbol="apply_tint" params={2} />
````

### Inline `.mdx` Kanban Board

```mdx
<KanbanBoard id="main" gateMode="strict">
  <Column id="todo" title="Todo">
    <Card id="TASK-01" title="Write API docs" priority="high" files={["docs/*"]} gates={["marrow check"]}>
      Add `<SymbolRef>` bindings for public APIs.
    </Card>
  </Column>
</KanbanBoard>
```

### Sealed Agent Council Ruling (`council/rulings/CR-01.mdx`)

```mdx
<CouncilRuling id="CR-01" topic="Kanban storage authority">
  <Decision>
    SQLite WAL for live state; MDX for specs and sealed rulings.
  </Decision>
  <Tally approve={1} amend={1} reject={0} abstain={0} />
  <Dissent seat="skeptic">Auto-export MDX on seal.</Dissent>
</CouncilRuling>
```

### 5 Whys & Fishbone RCA (`memory/rca/RCA-01.mdx`)

```mdx
<RootCause id="RCA-01" title="Doc mut drift">
  <Fishbone category="Context / Memory" cause="Outdated snippet" />
  <FiveWhys>
    <Why n={1}>Build failed</Why>
    <Why n={2}>Snippet missed mut</Why>
    <Why n={3}>No SymbolRef check</Why>
  </FiveWhys>
  <Countermeasures>
    - Enable SymbolRef check
  </Countermeasures>
</RootCause>
```

Full component catalog, diagnostic codes, and schemas live in [skills/marrow/references/](skills/marrow/references).

---

## CLI Command Reference

### Core

```sh
marrow init [dir] [--title NAME]
marrow build [dir]
marrow check [dir]
marrow serve [dir] [--port 3000]
```

### Collab Add-On (`"collab"`)

```sh
marrow context [--task ID] [--files a,b] [--q QUERY]

marrow task add <id> <title> [--board main] [--priority medium] [--files a,b] [--gates g1,g2] [--deps d1,d2] [--body TEXT]
marrow task import <file.mdx> [--board main]
marrow task claim <id> --agent <name> [--worktree PATH]
marrow task move <id> <col> [--actor NAME] [--note TEXT] [--verified]
marrow task list [--board all]
marrow task export [--board main] [--out docs/roadmap.mdx]

marrow chat post <channel> <agent> <body> [--role R] [--task ID] [--evidence E]
marrow chat list <channel>

marrow council open <id> <topic> --seats a,b,c [--options x,y] [--quorum N] [--card TASK-ID]
marrow council submit <id> --seat S --body TEXT [--round 1] [--kind position] [--target SEAT] [--evidence E]
marrow council show <id> [--seat viewer]
marrow council vote <id> --seat S --stance approve|amend|reject|block [--option O] [--reason R]
marrow council seal <id> --outcome O --summary S [--actions a,b] [--out council/rulings/ID.mdx]

marrow memory add <id> <learning|mistake> <title> <body> [--severity medium] [--files a,b] [--tags t1,t2] [--symbol file#sym]
marrow memory list [--kind all]
```

### TPS / 5S Add-On (`"tps"`)

```sh
marrow 5s [dir]
marrow andon pull <task-id> --by <actor> --reason <text> [--severity high] [--evidence E]
marrow andon resolve <id> --by <actor> --resolution <text>
marrow andon list
marrow rca add <id> <title> --why "1|2|3" [--fishbone "cat:cause"] [--fix "a,b"] [--trigger T] [--out path.mdx]
marrow rca list
marrow kaizen
```

---

## HTTP Web UI & REST API (`marrow serve`)

| Route | Layer | Description |
| --- | --- | --- |
| `GET /` | core | Hub dashboard with active plugin badges & summary stats |
| `GET /docs`, `GET /docs/{slug}` | core | Sidebar + rendered MDX article + right-hand TOC |
| `GET /kanban`, `/chat`, `/council`, `/memory` | `collab` | Server-rendered collaboration views |
| `GET /tps` | `tps` | 5S pillar scores, active Andon stops, RCAs, Kaizen cards |
| `GET /api/v1/health` | core | `{ ok, name, version, plugins }` |
| `GET /api/v1/tasks[?board=...]` | `collab` | JSON list of `KanbanCard` |
| `GET /api/v1/chat?channel=...` | `collab` | JSON list of `ChatMessage` |
| `GET /api/v1/council` | `collab` | JSON list of `CouncilSession` |
| `GET /api/v1/memory` | `collab` | JSON list of `MemoryEntry` |
| `GET /api/v1/tps/kaizen` | `tps` | JSON `KaizenDigest` |
| `GET /api/v1/tps/andon` | `tps` | JSON list of active `AndonEvent` |

---

## Verification Status (`v0.1.0`)

* `blood check`: **clean** across all 4 packages
* `blood test`: **14/14 passed** (`marrow.mdx`: 7, `marrow.collab`: 3, `marrow.tps`: 2, `marrow.app`: 2)
* `blood build`: **`out/marrow` (`6.6 MiB` `x86_64-unknown-linux-gnu` release)**
* End-to-end CLI smoke test verified: `init`, `check` (`0` diagnostics), `build`, `task import/claim/list`, `chat`, blind-round `council` reveal + `vote` + `seal` → `.mdx`, repeat-hit `memory`, `context`, `andon pull/resolve`, `rca` → `.mdx`, `5s` (`95/100`), and `kaizen`.
* `blood lint`: 0 errors (3 minor `clone_in_loop` warnings & style advice remain).

### Planned / Future Enhancements

* Live browser POST forms, drag-and-drop Kanban, and SSE streaming in `serve` mode.
* Optional `bjs` JS/JSX SSR bridge for arbitrary JavaScript expressions inside `.mdx`.
* Clean up remaining `blood lint` style advice (`cfg` → `config`, `clone_in_loop`).

---

## Repository Description & Topics (GitHub / PLASMA)

**Short description:**
> Pure-Blood Docusaurus-style MDX documentation engine with pluggable Kanban, Chat Boards, blind-round Agent Council, scoped agent memory, and optional 5S / Toyota Production System (Andon, Poka-Yoke, 5 Whys RCA, Kaizen) add-ons.

**Tags / Topics:**
`blood`, `blood-lang`, `blood-language`, `bloodlang`, `documentation`, `docusaurus`, `mdx`, `markdown`, `static-site-generator`, `kanban`, `multi-agent`, `ai-agents`, `agent-council`, `sqlite`, `5s`, `toyota-production-system`, `kaizen`, `andon`, `poka-yoke`, `root-cause-analysis`, `zero-ffi`, `cli`

---

## License

MIT — see [LICENSE](LICENSE).
