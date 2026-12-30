# Marrow Collab Reference — Kanban, Chat Boards, Council & Memory

Enabled when `"collab"` is listed under `[plugins] enabled` in `marrow.toml`.
Live mutable state is stored in SQLite (`<site.db_path>`, default
`.marrow/marrow.db`); `.mdx` holds authored specs, inline/exported boards,
sealed Council rulings, and exported memory snapshots.

## 1. Hybrid SQLite + `.mdx` Kanban (`marrow task`)

| Command | Behavior |
| --- | --- |
| `marrow task add <id> <title> [--board main] [--priority medium] [--files a,b] [--gates g1,g2] [--deps d1,d2] [--body TEXT]` | Creates or replaces a card in SQLite |
| `marrow task import <file.mdx> [--board main]` | Parses `<Column>`/`<Card>` tags from `.mdx` and upserts into SQLite |
| `marrow task claim <id> --agent <name> [--worktree PATH]` | Rejects if frozen by Andon, claimed by another agent, blocked by unfinished `dependsOn`, or violating TPS WIP/overlap limits; moves `todo` → `in_progress` |
| `marrow task move <id> <col> [--actor NAME] [--note TEXT] [--verified]` | Rejects moves while Andon-frozen (except back to `todo`) or entering `done` with unfinished dependencies; increments `bounce_count` when moving backward from `review`/`done` |
| `marrow task list [--board all]` | Prints `id`, `[column]`, optional `[ANDON]`, `owner`, `title` |
| `marrow task export [--board main] [--out docs/roadmap.mdx]` | Exports clean `<KanbanBoard>` `.mdx` snapshot |

Standard columns: `todo`, `in_progress`, `review`, `done`.

### Inline `.mdx` Board Example

```mdx
<KanbanBoard id="main" gateMode="strict">
  <Column id="todo" title="Todo">
    <Card
      id="TASK-01"
      title="Write API docs"
      priority="high"
      files={["docs/*"]}
      gates={["marrow check"]}
      dependsOn={[]}
    >
      Add `<SymbolRef>` bindings for public APIs.
    </Card>
  </Column>
</KanbanBoard>
```

## 2. Async Chat Boards (`marrow chat`)

```sh
marrow chat post <channel> <agent> <body> [--role R] [--task ID] [--evidence E]
marrow chat list <channel>
```

Leading `#` on channel names is stripped automatically (`#handoffs` → `handoffs`).
Andon stops automatically post to channel `andon`.

## 3. Blind-Round Agent Council (`marrow council`)

Designed to stop anchoring and groupthink among parallel agents:

| Phase | Rules |
| --- | --- |
| **1. `blind`** | While `phase == "blind"`, `council show <ID> --seat <viewer>` hides other seats' Round 1 entries. Only `chair` can inspect all entries during blind phase. |
| **2. `cross_exam`** | Automatically activates once **every registered seat** submits a Round 1 entry. Seats rebut peers with `--round 2 --target <seat> --evidence <ref>`. |
| **3. Voting** | `approve`, `amend`, `reject`, `block`, or `abstain`. `block` and `reject` **fail** if `--reason` is empty. |
| **4. `sealed`** | `council seal` checks `votes >= quorum` (and `human` vote if `require_human` is set), locks the session, and emits `<CouncilRuling>` `.mdx` (default `council/rulings/<ID>.mdx`) including `<Tally>`, `<Dissent>`, `<ActionItems>`, and full `<Details>` deliberation record. |

```sh
marrow council open CR-01 "Kanban storage" --seats architect,skeptic --options mdx,hybrid --quorum 2 [--card TASK-01]
marrow council submit CR-01 --seat architect --body "Prefer hybrid" [--round 1] [--kind position] [--target SEAT] [--evidence FILE]
marrow council show CR-01 --seat skeptic
marrow council vote CR-01 --seat skeptic --stance amend --option hybrid --reason "Keep MDX exports"
marrow council seal CR-01 --outcome hybrid --summary "SQLite WAL + MDX snapshots." [--actions "a,b"] [--out council/rulings/CR-01.mdx]
```

## 4. Learnings & Mistakes Memory (`marrow memory` + `marrow context`)

```sh
marrow memory add <id> <learning|mistake> <title> <body> [--severity medium] [--files a,b] [--tags t1,t2] [--symbol file#sym] [--agent NAME]
marrow memory list [--kind all]
marrow context [--task ID] [--files a,b] [--q QUERY]
```

- Re-recording an existing `id` increments `hits` (`1 → 2 → 3 ...`).
- `marrow context` returns a compact JSON `ContextBundle`:

```json
{
  "task": { "id": "TASK-01", "files": ["docs/*"], "...": "..." },
  "learnings": [],
  "mistakes": [
    { "id": "M-01", "title": "Missing mut", "hits": 3, "applies_to": ["docs/*"] }
  ],
  "rulings": [],
  "recent_messages": []
}
```

Matching rules: glob-matches `applies_to` against task `files` + `--files`,
falls back to substring match on `title`, `body`, and `tags` when `--q` is set.
Sealed rulings match by `linked_card == task_id` or `--q`.

## 5. HTTP Web UI & JSON REST API (`marrow serve`)

| Method / Route | Plugin | Description |
| --- | --- | --- |
| `GET /` | core | Dashboard with enabled add-on badges & stats |
| `GET /docs`, `GET /docs/{slug}` | core | Sidebar + MDX article + right-hand TOC |
| `GET /kanban`, `/chat`, `/council`, `/memory` | `collab` | Server-rendered collaboration views |
| `GET /tps` | `tps` | 5S pillars, active Andons, RCAs, Kaizen cards |
| `GET /api/v1/health` | core | `{ ok, name, version, plugins }` |
| `GET /api/v1/tasks[?board=...]` | `collab` | JSON array of `KanbanCard` |
| `GET /api/v1/chat?channel=...` | `collab` | JSON array of `ChatMessage` |
| `GET /api/v1/council` | `collab` | JSON array of `CouncilSession` |
| `GET /api/v1/memory` | `collab` | JSON array of `MemoryEntry` |
| `GET /api/v1/tps/kaizen` | `tps` | JSON `KaizenDigest` |
| `GET /api/v1/tps/andon` | `tps` | JSON array of active `AndonEvent` |
